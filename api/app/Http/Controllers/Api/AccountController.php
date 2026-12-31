<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetResource;
use App\Models\Block;
use App\Models\HealthRecord;
use App\Models\Message;
use App\Models\Pet;
use App\Models\PetMatch;
use App\Models\PetPhoto;
use App\Models\Report;
use App\Notifications\DataExport;
use App\Services\PhotoStorage;
use App\Services\VerificationService;
use App\Support\ApiException;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AccountController extends Controller
{
    public function destroy(Request $request, PhotoStorage $photos, VerificationService $verifications): Response
    {
        $user = $request->user();
        $password = $request->validate(['password' => ['required', 'string', 'max:200']])['password'];
        // 422, because clients treat 401 as an expired session.
        if (! Hash::check($password, $user->password)) {
            throw new ApiException(422, 'incorrect_password', 'That password is incorrect.');
        }

        $pets = fn () => Pet::where('owner_id', $user->id)->select('id');
        $paths = DB::transaction(function () use ($user, $pets, $verifications) {
            $paths = PetPhoto::whereIn('pet_id', $pets())->get(['path', 'thumbnail_path'])
                ->flatMap(fn (PetPhoto $p) => [$p->path, $p->thumbnail_path])
                ->push($user->ownerProfile?->photo_path)
                ->merge($verifications->paths(HealthRecord::whereIn('pet_id', $pets())))->all();

            // These tables have no foreign key to cascade from.
            DB::table('notifications')->whereIn(DB::raw("(data::json->>'match_id')::uuid"), PetMatch::involving($user->id)->select('id'))->delete();
            $user->notifications()->delete();
            $user->tokens()->delete();
            DB::table('audit_logs')->insert([
                'actor_id' => $user->id, 'action' => 'account.deleted', 'subject_type' => 'user', 'subject_id' => $user->id,
            ]);
            $user->delete();

            return $paths;
        });
        $photos->delete(...$paths);

        return response()->noContent();
    }

    public function export(Request $request): Response
    {
        $user = $request->user();
        $pets = $user->pets()->with([...PetResource::WITH, 'modes.preference'])
            ->select('*')->selectRaw('ST_Y(discovery_location::geometry) as lat, ST_X(discovery_location::geometry) as lng')->get();

        $user->notify(new DataExport([
            'exported_at' => now()->toIso8601String(),
            'account' => $user->only(['id', 'email', 'email_verified_at', 'created_at']),
            'profile' => $user->ownerProfile?->only(['display_name', 'phone', 'city_or_service_area', 'location_precision', 'identity_status']),
            'consents' => $user->consents()->get(['type', 'policy_version', 'granted_at', 'withdrawn_at']),
            'pets' => $pets->map(fn (Pet $p) => (new PetResource($p))->resolve($request) + [
                'approximate_location' => $p->lat === null ? null : ['latitude' => $p->lat, 'longitude' => $p->lng],
                'preferences' => $p->modes->mapWithKeys(fn ($m) => [$m->mode => $m->preference?->toApi()]),
            ]),
            'swipes' => DB::table('swipes')->where('user_id', $user->id)->get(['pet_id', 'target_pet_id', 'mode', 'action', 'created_at']),
            'matches' => PetMatch::involving($user->id)->get(['id', 'pet_a_id', 'pet_b_id', 'mode', 'created_at', 'ended_at']),
            // Only the owner's own messages; the rest belong to other people.
            'messages_sent' => Message::where('sender_id', $user->id)->oldest()->get(['conversation_id', 'body', 'created_at']),
            'blocked_accounts' => Block::where('blocker_id', $user->id)->with('blocked.ownerProfile')->get()
                ->map(fn (Block $b) => ['display_name' => $b->blocked->ownerProfile?->display_name, 'blocked_at' => $b->created_at]),
            'reports_made' => Report::where('reporter_id', $user->id)->get(['subject_type', 'reason', 'details', 'created_at']),
        ]));

        return response()->noContent();
    }
}

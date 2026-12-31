<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\HealthRecord;
use App\Models\Pet;
use App\Notifications\ReviewDecided;
use App\Services\MatchingService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Laravel\Sanctum\PersonalAccessToken;

class NotificationController extends Controller
{
    /** Cheap summary for polling: unread alerts and unread message counts per match. */
    public function index(Request $request, MatchingService $matching): JsonResponse
    {
        $user = $request->user();
        $visible = $matching->visible($user->id)->withoutEagerLoads()->select('matches.id');

        $unread = DB::table('messages')->join('conversations', 'conversations.id', '=', 'messages.conversation_id')
            ->whereIn('conversations.match_id', $visible)
            ->where('messages.sender_id', '!=', $user->id)->whereNull('messages.read_at')
            ->groupBy('conversations.match_id')
            ->selectRaw('conversations.match_id, count(*) as total')
            ->pluck('total', 'conversations.match_id');

        $records = HealthRecord::whereIn('pet_id', Pet::where('owner_id', $user->id)->select('id'))->select('id');
        $alerts = $user->unreadNotifications()
            ->where(fn ($q) => $q->whereIn(DB::raw("(data::json->>'match_id')::uuid"), $visible)
                ->when($user->hasConsent('health_records'), fn ($q) => $q->orWhere(fn ($q) => $q
                    ->where('type', ReviewDecided::TYPE)
                    ->whereIn(DB::raw("(data::json->>'record_id')::uuid"), $records))))
            ->limit(20)->get()
            ->map(fn ($n) => ['id' => $n->id] + $n->data + ['created_at' => $n->created_at->toIso8601String()]);

        return response()->json(['data' => ['alerts' => $alerts, 'unread' => (object) $unread->all()]]);
    }

    public function read(Request $request): Response
    {
        $data = $request->validate(['ids' => ['sometimes', 'array', 'max:50'], 'ids.*' => ['uuid']]);
        $request->user()->unreadNotifications()
            ->when(isset($data['ids']), fn ($q) => $q->whereIn('id', $data['ids']))
            ->update(['read_at' => now()]);

        return response()->noContent();
    }

    public function storeDevice(Request $request): Response
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:512'],
            'platform' => ['required', Rule::in(['android', 'ios'])],
        ]);
        $user = $request->user();
        $session = $this->sessionId($request);

        DB::transaction(function () use ($data, $user, $session) {
            // A device belongs to whoever signed in on it last.
            DB::table('device_tokens')->where('token', $data['token'])
                ->when($session, fn ($q) => $q->orWhere('access_token_id', $session))->delete();
            DB::table('device_tokens')->insert($data + [
                'user_id' => $user->id, 'access_token_id' => $session, 'created_at' => now(), 'updated_at' => now(),
            ]);
        });

        return response()->noContent();
    }

    public function destroyDevice(Request $request): Response
    {
        $session = $this->sessionId($request);
        DB::table('device_tokens')->where('user_id', $request->user()->id)
            ->when($session, fn ($q) => $q->where('access_token_id', $session))->delete();

        return response()->noContent();
    }

    private function sessionId(Request $request): ?int
    {
        $token = $request->user()->currentAccessToken();

        return $token instanceof PersonalAccessToken ? $token->id : null;
    }
}

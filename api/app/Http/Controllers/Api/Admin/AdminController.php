<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Middleware\EnsureStaff;
use App\Models\PetPhoto;
use App\Models\Report;
use App\Models\User;
use App\Models\Verification;
use App\Support\ApiException;
use App\Support\Audit;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class AdminController extends Controller
{
    public const SESSION_HOURS = 8;

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate(['email' => ['required', 'string', 'email', 'max:255'], 'password' => ['required', 'string', 'max:255']]);
        $user = User::where('email', Str::lower(trim($data['email'])))->first();
        if (! $user) {
            Hash::make($data['password']);
        }
        // One answer for every failure, so staff accounts can't be identified.
        if (! $user || ! Hash::check($data['password'], $user->password)
            || ! $user->isActive() || ! $user->hasVerifiedEmail() || $user->permissions() === []) {
            throw new ApiException(401, 'invalid_credentials', 'The email or password is incorrect, or this account has no access.');
        }

        $expires = now()->addHours(self::SESSION_HOURS);
        $token = $user->createToken('admin', [EnsureStaff::ABILITY], $expires);
        Audit::log($user->id, 'staff.login', 'user', $user->id);

        return response()->json(['data' => [
            'token' => $token->plainTextToken, 'expires_at' => $expires->toIso8601String(), 'user' => self::staff($user),
        ]]);
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(['data' => self::staff($request->user())]);
    }

    public function overview(Request $request): JsonResponse
    {
        $can = $request->user()->permissions();
        $counts = [];
        if (in_array('moderate', $can, true)) {
            $counts += [
                'urgent_reports' => Report::whereIn('status', Report::OPEN)->where('priority', 'urgent')->count(),
                'open_reports' => Report::whereIn('status', Report::OPEN)->count(),
                'pending_photos' => PetPhoto::where('moderation_status', 'pending')->count(),
            ];
        }
        if (in_array('verify', $can, true)) {
            $counts['pending_verifications'] = Verification::whereNotNull('health_record_id')->whereIn('status', Verification::OPEN)->count();
        }

        return response()->json(['data' => $counts]);
    }

    public function auditLogs(Request $request): JsonResponse
    {
        [$q, $status] = self::filters($request, ['verification', 'moderation', 'staff', 'account']);
        $page = DB::table('audit_logs')->leftJoin('users', 'users.id', '=', 'audit_logs.actor_id')
            ->select('audit_logs.*', 'users.email as actor')
            ->when($status, fn ($b) => $b->where('action', 'like', "{$status}.%"))
            ->when($q, fn ($b) => $b->where(fn ($b) => $b->where('action', 'ilike', $q)->orWhere('reason', 'ilike', $q)
                ->orWhere('users.email', 'ilike', $q)->orWhereRaw('subject_id::text ilike ?', [$q])))
            ->orderByDesc('audit_logs.id')->paginate(25);

        return self::page($page, fn ($l) => [
            'id' => $l->id, 'actor' => $l->actor ?? ($l->actor_id ? 'Deleted account' : 'System'),
            'action' => $l->action, 'subject_type' => $l->subject_type, 'subject_id' => $l->subject_id,
            'reason' => $l->reason, 'metadata' => json_decode($l->metadata), 'created_at' => self::time($l->created_at),
        ]);
    }

    /** @return array{0: ?string, 1: ?string} An escaped ILIKE pattern and a status. */
    public static function filters(Request $request, array $statuses): array
    {
        $data = $request->validate([
            'q' => ['nullable', 'string', 'max:100'],
            'status' => ['nullable', 'in:'.implode(',', $statuses)],
            'page' => ['sometimes', 'integer', 'between:1,10000'],
        ]);
        $q = $data['q'] ?? null;

        return [$q === null ? null : '%'.addcslashes($q, '\\%_').'%', $data['status'] ?? null];
    }

    public static function page(LengthAwarePaginator $page, \Closure $map): JsonResponse
    {
        return response()->json([
            'data' => collect($page->items())->map($map)->values(),
            'meta' => ['page' => $page->currentPage(), 'last_page' => $page->lastPage(), 'total' => $page->total()],
        ]);
    }

    public static function time($value): ?string
    {
        return $value ? Carbon::parse($value)->toIso8601String() : null;
    }

    private static function staff(User $user): array
    {
        return ['id' => $user->id, 'email' => $user->email, 'role' => $user->role, 'permissions' => $user->permissions()];
    }
}

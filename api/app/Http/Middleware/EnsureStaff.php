<?php

namespace App\Http\Middleware;

use App\Models\User;
use App\Support\ApiException;
use Closure;
use Illuminate\Http\Request;
use Laravel\Sanctum\PersonalAccessToken;
use Symfony\Component\HttpFoundation\Response;

class EnsureStaff
{
    public const ABILITY = 'staff';

    public function handle(Request $request, Closure $next, ?string $permission = null): Response
    {
        $user = $request->user();
        $token = $user->currentAccessToken();

        // Mobile tokens hold '*', so check for the exact ability issued at admin login.
        if (! $token instanceof PersonalAccessToken || ! in_array(self::ABILITY, $token->abilities ?? [], true)) {
            throw new ApiException(401, 'unauthenticated', 'Please log in to continue.');
        }
        $permissions = $user instanceof User && $user->isActive() ? $user->permissions() : [];
        if ($permissions === []) {
            throw new ApiException(401, 'unauthenticated', 'Please log in to continue.');
        }
        if ($permission && ! in_array($permission, $permissions, true)) {
            throw new ApiException(403, 'forbidden', "You don't have access to this.");
        }

        return $next($request);
    }
}

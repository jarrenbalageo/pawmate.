<?php

namespace App\Http\Middleware;

use App\Support\ApiException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Gates routes by onboarding stage: active, verified, or consented. */
class EnsureAccountReady
{
    public function handle(Request $request, Closure $next, string $stage = 'active'): Response
    {
        $user = $request->user();

        if (! $user->isActive()) {
            throw new ApiException(403, 'account_restricted', 'This account is restricted. Contact support for help.');
        }
        if ($stage !== 'active' && ! $user->hasVerifiedEmail()) {
            throw new ApiException(403, 'email_unverified', 'Verify your email to continue.');
        }
        if ($stage === 'consented' && $user->pendingConsents() !== []) {
            throw new ApiException(403, 'consent_required', 'Accept the current policies to continue.');
        }

        return $next($request);
    }
}

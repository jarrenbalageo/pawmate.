<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;

class AppServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        $identity = function (Request $request): string {
            $email = $request->input('email');

            return $request->user()?->id ?? (is_string($email) ? Str::lower(trim($email)) : $request->ip());
        };

        RateLimiter::for('api', fn (Request $r) => Limit::perMinute(120)->by($r->user()?->id ?: $r->ip()));

        RateLimiter::for('uploads', fn (Request $r) => Limit::perMinute(20)->by('uploads:'.$r->user()->id));

        RateLimiter::for('messages', fn (Request $r) => Limit::perMinute(30)->by('messages:'.$r->user()->id));

        RateLimiter::for('reports', fn (Request $r) => Limit::perHour(20)->by('reports:'.$r->user()->id));

        // Limits probing other owners' locations by moving around the map.
        RateLimiter::for('location', fn (Request $r) => Limit::perHour(20)->by('location:'.$r->user()->id));

        RateLimiter::for('auth', fn (Request $r) => [
            Limit::perMinute(10)->by('auth:'.$r->path().':'.$identity($r)),
            Limit::perMinute(30)->by('auth-ip:'.$r->ip()),
        ]);

        // Caps guesses against six-digit codes over a longer window.
        RateLimiter::for('codes', fn (Request $r) => [
            Limit::perHour(5)->by('codes:'.$r->path().':'.$identity($r)),
            Limit::perHour(20)->by('codes-ip:'.$r->ip()),
        ]);
    }
}

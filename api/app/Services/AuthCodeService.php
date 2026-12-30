<?php

namespace App\Services;

use App\Models\AuthCode;
use App\Models\User;
use App\Notifications\AuthCodeNotification;
use Illuminate\Support\Facades\DB;

class AuthCodeService
{
    /** Returns false when a code was issued too recently. */
    public function issue(User $user, string $purpose): bool
    {
        $config = config('pawmate.auth_code');
        $code = str_pad((string) random_int(0, 999999), 6, '0', STR_PAD_LEFT);

        $issued = DB::transaction(function () use ($user, $purpose, $code, $config) {
            // Serializes concurrent issues for the same user.
            User::whereKey($user->id)->lockForUpdate()->first();

            $existing = $this->find($user, $purpose);
            if ($existing && $existing->created_at->gt(now()->subSeconds($config['resend_seconds']))) {
                return false;
            }

            AuthCode::updateOrCreate(
                ['user_id' => $user->id, 'purpose' => $purpose],
                [
                    'code_hash' => $this->hash($user, $purpose, $code),
                    'attempts' => 0,
                    'expires_at' => now()->addMinutes($config['ttl_minutes']),
                    'created_at' => now(),
                ],
            );

            return true;
        });

        if ($issued) {
            $user->notify(new AuthCodeNotification($purpose, $code));
        }

        return $issued;
    }

    public function consume(User $user, string $purpose, string $code): bool
    {
        return DB::transaction(function () use ($user, $purpose, $code) {
            $record = $this->find($user, $purpose, lock: true);

            if (! $record
                || $record->expires_at->isPast()
                || $record->attempts >= config('pawmate.auth_code.max_attempts')) {
                return false;
            }

            if (! hash_equals($record->code_hash, $this->hash($user, $purpose, $code))) {
                // Kept after lockout so the resend cooldown still applies.
                $record->increment('attempts');

                return false;
            }

            $record->delete();

            return true;
        });
    }

    private function find(User $user, string $purpose, bool $lock = false): ?AuthCode
    {
        return AuthCode::where(['user_id' => $user->id, 'purpose' => $purpose])
            ->when($lock, fn ($q) => $q->lockForUpdate())
            ->first();
    }

    private function hash(User $user, string $purpose, string $code): string
    {
        return hash_hmac('sha256', "{$user->id}|{$purpose}|{$code}", config('app.key'));
    }
}

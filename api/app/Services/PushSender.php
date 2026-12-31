<?php

namespace App\Services;

use Illuminate\Notifications\Notification;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Throwable;

/** Firebase Cloud Messaging over HTTP v1. Does nothing until credentials are configured. */
class PushSender
{
    /** Notification channel entry point. */
    public function send(object $notifiable, Notification $notification): void
    {
        $data = $notification->toArray($notifiable);
        defer(fn () => $this->push($notifiable->id, $data['title'], $data['body'], [
            'type' => $data['type'], 'match_id' => $data['match_id'],
        ]));
    }

    private function push(string $userId, string $title, string $body, array $data): void
    {
        $account = $this->account();
        if (! $account) {
            return;
        }

        $tokens = DB::table('device_tokens')->leftJoin('personal_access_tokens as t', 't.id', '=', 'device_tokens.access_token_id')
            ->where('user_id', $userId)
            ->where(fn ($q) => $q->whereNull('t.expires_at')->orWhere('t.expires_at', '>', now()))
            ->pluck('device_tokens.token');

        foreach ($tokens as $token) {
            try {
                $response = Http::withToken($this->accessToken($account))->timeout(5)->post(
                    "https://fcm.googleapis.com/v1/projects/{$account['project_id']}/messages:send",
                    ['message' => [
                        'fid' => $token, // Devices register their Firebase Installation ID.
                        'notification' => ['title' => $title, 'body' => $body],
                        'data' => $data,
                        'android' => ['collapse_key' => $data['match_id'] ?? null, 'notification' => ['tag' => $data['match_id'] ?? null]],
                        'apns' => ['headers' => ['apns-collapse-id' => $data['match_id'] ?? ''], 'payload' => ['aps' => ['sound' => 'default']]],
                    ]],
                );
                if ($response->status() === 404) {
                    DB::table('device_tokens')->where('token', $token)->delete();
                } elseif ($response->failed()) {
                    Log::warning('Push rejected', ['status' => $response->status(), 'code' => $response->json('error.status')]);
                }
            } catch (Throwable $e) {
                Log::warning('Push failed', ['error' => $e::class]);

                return;
            }
        }
    }

    private function account(): ?array
    {
        $path = config('pawmate.push.credentials');
        if ($path === null && file_exists(storage_path('app/private/fcm.json'))) {
            $path = storage_path('app/private/fcm.json');
        }
        if (! $path) {
            return null;
        }
        $account = is_readable($path) ? json_decode(file_get_contents($path), true) : null;
        if (! isset($account['project_id'], $account['client_email'], $account['private_key'])) {
            Log::warning('FCM credentials are missing or invalid');

            return null;
        }

        return $account;
    }

    private function accessToken(array $account): string
    {
        return Cache::remember('fcm:'.md5($account['client_email']), 3000, function () use ($account) {
            $encode = fn (string $s) => rtrim(strtr(base64_encode($s), '+/', '-_'), '=');
            $url = 'https://oauth2.googleapis.com/token';
            $jwt = $encode('{"alg":"RS256","typ":"JWT"}').'.'.$encode(json_encode([
                'iss' => $account['client_email'],
                'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
                'aud' => $url, 'iat' => time(), 'exp' => time() + 3600,
            ]));
            if (! openssl_sign($jwt, $signature, $account['private_key'], OPENSSL_ALGO_SHA256)) {
                throw new \RuntimeException('Could not sign FCM assertion.');
            }

            return Http::asForm()->timeout(5)->post($url, [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $jwt.'.'.$encode($signature),
            ])->throw()->json('access_token');
        });
    }
}

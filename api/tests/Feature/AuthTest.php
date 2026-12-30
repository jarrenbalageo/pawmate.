<?php

namespace Tests\Feature;

use App\Models\AuthCode;
use App\Models\User;
use App\Notifications\AuthCodeNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Route;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    private const API = '/api/v1';

    protected function setUp(): void
    {
        parent::setUp();
        Notification::fake();
    }

    private function sentCode(User $user, string $purpose): string
    {
        $code = null;
        Notification::assertSentTo($user, AuthCodeNotification::class, function ($n) use ($purpose, &$code) {
            if ($n->purpose === $purpose) {
                $code = $n->code;
            }

            return true;
        });

        return $code;
    }

    private function wrong(string $code): string
    {
        return $code === '000000' ? '111111' : '000000';
    }

    private function tokenFor(User $user): string
    {
        return $user->createToken('test')->plainTextToken;
    }

    private function freshAuth(): static
    {
        $this->app['auth']->forgetGuards();

        return $this;
    }

    public function test_register_verify_consent_and_logout(): void
    {
        $res = $this->postJson(self::API.'/auth/register', ['email' => ' Owner@Example.com ', 'password' => 'secret123'])
            ->assertCreated()
            ->assertJsonPath('data.user.email', 'owner@example.com')
            ->assertJsonPath('data.user.email_verified', false)
            ->assertJsonMissingPath('data.user.password')
            ->assertHeader('X-Request-Id');

        $user = User::firstWhere('email', 'owner@example.com');
        $this->withToken($res->json('data.token'));

        $this->postJson(self::API.'/consents', [])->assertForbidden()->assertJsonPath('error.code', 'email_unverified');

        $me = $this->postJson(self::API.'/auth/verify-email', ['code' => $this->sentCode($user, AuthCode::VERIFY_EMAIL)])
            ->assertOk()->assertJsonPath('data.email_verified', true);
        $this->assertCount(4, $me->json('data.pending_consents'));

        $body = ['consents' => $me->json('data.pending_consents')];
        $this->postJson(self::API.'/consents', $body)->assertOk()->assertJsonPath('data.pending_consents', []);
        $this->postJson(self::API.'/consents', $body)->assertOk();
        $this->assertSame(4, $user->consents()->count());
        $this->getJson(self::API.'/consents')->assertOk()->assertJsonCount(4, 'data');

        $this->postJson(self::API.'/auth/logout')->assertNoContent();
        $this->freshAuth()->getJson(self::API.'/me')->assertUnauthorized()->assertJsonPath('error.code', 'unauthenticated');
    }

    public function test_validation_and_errors_use_the_envelope(): void
    {
        User::factory()->create(['email' => 'taken@example.com']);

        $this->postJson(self::API.'/auth/register', ['email' => 'TAKEN@example.com', 'password' => 'short'])
            ->assertUnprocessable()
            ->assertJsonPath('error.code', 'validation_failed')
            ->assertJsonStructure(['error' => ['message', 'request_id', 'fields' => ['email', 'password']]]);

        $this->postJson(self::API.'/auth/login', ['email' => ['x'], 'password' => 'y'])->assertUnprocessable();
        $this->get(self::API.'/me')->assertUnauthorized()->assertJsonPath('error.code', 'unauthenticated');
        $this->getJson(self::API.'/nope')->assertNotFound()->assertJsonPath('error.code', 'not_found');
    }

    public function test_login_checks_credentials_and_status(): void
    {
        $user = User::factory()->create();
        $login = fn (string $email, string $pw) => $this->postJson(self::API.'/auth/login', ['email' => $email, 'password' => $pw]);

        $login($user->email, 'wrong')->assertUnauthorized()->assertJsonPath('error.code', 'invalid_credentials');
        $login('none@example.com', 'password')->assertUnauthorized();
        $token = $login($user->email, 'password')->assertOk()->json('data.token');

        $user->forceFill(['status' => 'suspended'])->save();
        $login($user->email, 'password')->assertForbidden()->assertJsonPath('error.code', 'account_restricted');
        $this->withToken($token)->getJson(self::API.'/me')->assertForbidden();
    }

    public function test_login_is_rate_limited(): void
    {
        for ($i = 0; $i < 10; $i++) {
            $this->postJson(self::API.'/auth/login', ['email' => 'a@example.com', 'password' => 'nope']);
        }
        $this->postJson(self::API.'/auth/login', ['email' => 'a@example.com', 'password' => 'nope'])
            ->assertTooManyRequests()->assertJsonPath('error.code', 'rate_limited');
    }

    public function test_codes_lock_expire_and_respect_cooldown(): void
    {
        $user = User::factory()->unverified()->create();
        $this->withToken($this->tokenFor($user));

        $this->postJson(self::API.'/auth/resend-verification')->assertAccepted();
        $this->postJson(self::API.'/auth/resend-verification')->assertTooManyRequests();
        $code = $this->sentCode($user, AuthCode::VERIFY_EMAIL);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson(self::API.'/auth/verify-email', ['code' => $this->wrong($code)])->assertUnprocessable();
        }
        $this->postJson(self::API.'/auth/verify-email', ['code' => $code])->assertUnprocessable();

        $this->travel(2)->minutes();
        $this->postJson(self::API.'/auth/resend-verification')->assertAccepted();
        $code = $this->sentCode($user, AuthCode::VERIFY_EMAIL);
        $this->travel(16)->minutes();
        $this->postJson(self::API.'/auth/verify-email', ['code' => $code])->assertUnprocessable();
        $this->assertFalse($user->fresh()->hasVerifiedEmail());
    }

    public function test_password_reset_revokes_tokens_and_is_single_use(): void
    {
        $user = User::factory()->create();
        $this->tokenFor($user);

        $unknown = $this->postJson(self::API.'/auth/forgot-password', ['email' => 'none@example.com'])->assertAccepted();
        $known = $this->postJson(self::API.'/auth/forgot-password', ['email' => $user->email])->assertAccepted();
        $this->assertSame($unknown->json(), $known->json());

        $body = ['email' => $user->email, 'code' => $this->sentCode($user, AuthCode::RESET_PASSWORD), 'password' => 'newpass123'];
        $this->postJson(self::API.'/auth/reset-password', $body)->assertNoContent();

        $this->assertTrue(Hash::check('newpass123', $user->fresh()->password));
        $this->assertSame(0, $user->tokens()->count());
        $this->postJson(self::API.'/auth/reset-password', $body)->assertUnprocessable();
    }

    public function test_consent_versions_withdrawal_and_gate(): void
    {
        Route::middleware(['api', 'auth:sanctum', 'account:consented'])->get('/api/gated', fn () => 'ok');
        $user = User::factory()->create();
        $this->withToken($this->tokenFor($user));

        $this->getJson('/api/gated')->assertForbidden()->assertJsonPath('error.code', 'consent_required');
        $this->postJson(self::API.'/consents', ['consents' => [['type' => 'terms', 'version' => 'old']]])
            ->assertConflict()->assertJsonPath('error.code', 'policy_outdated');

        $all = config('pawmate.policies.required') + config('pawmate.policies.optional');
        $this->postJson(self::API.'/consents', ['consents' => collect($all)->map(fn ($v, $t) => ['type' => $t, 'version' => $v])->values()->all()])->assertOk();
        $this->getJson('/api/gated')->assertOk();

        $this->deleteJson(self::API.'/consents/terms')->assertUnprocessable();
        $this->deleteJson(self::API.'/consents/health_records')->assertOk();
        $this->assertNotNull($user->consents()->firstWhere('type', 'health_records')->withdrawn_at);

        config(['pawmate.policies.required.terms' => 'v2']);
        $this->getJson(self::API.'/me')->assertJsonPath('data.pending_consents', [['type' => 'terms', 'version' => 'v2']]);
    }
}

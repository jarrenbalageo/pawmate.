<?php

namespace Tests\Feature;

use App\Models\User;
use App\Notifications\AuthCodeNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Notifications\Events\NotificationSent;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/** Walks two owners through the MVP acceptance criteria using only the API. */
class AcceptanceTest extends TestCase
{
    use RefreshDatabase;

    private const PASSWORD = 'secret123';

    private string $code;

    private function api(?string $token, string $method, string $path, array $body = []): TestResponse
    {
        $this->app['auth']->forgetGuards();

        return $this->json($method, "/api/v1{$path}", $body, $token ? ['Authorization' => "Bearer {$token}"] : []);
    }

    private function image(): array
    {
        return ['photo' => UploadedFile::fake()->image('a.jpg', 400, 400)];
    }

    private function signUp(string $name): string
    {
        $email = strtolower($name).'@example.com';
        $token = $this->api(null, 'POST', '/auth/register', ['email' => $email, 'password' => self::PASSWORD])->assertCreated()->json('data.token');

        $me = $this->api($token, 'POST', '/auth/verify-email', ['code' => $this->code])->assertOk()->json('data');
        $health = ['type' => 'health_records', 'version' => $me['health_records_consent']['version']];
        $this->api($token, 'POST', '/consents', ['consents' => [...$me['pending_consents'], $health]])->assertOk();
        $this->api($token, 'PATCH', '/me', ['display_name' => $name, 'city_or_service_area' => 'Baguio', 'location_precision' => 'approximate'])->assertOk();

        return $token;
    }

    private function activePet(string $token, string $name, string $sex): string
    {
        $dog = DB::table('species')->where('slug', 'dog')->value('id');
        $id = $this->api($token, 'POST', '/pets', ['name' => $name])->assertCreated()->json('data.id');
        $this->api($token, 'PATCH', "/pets/{$id}", [
            'species_id' => $dog, 'breed_id' => DB::table('breeds')->where('species_id', $dog)->value('id'),
            'sex' => $sex, 'date_of_birth' => today()->subYears(3)->toDateString(), 'age_confidence' => 'exact',
            'size_category' => 'medium', 'temperament_tags' => ['calm'], 'activity_level' => 'moderate', 'bio' => 'Friendly.',
        ])->assertOk();
        $this->api($token, 'PUT', "/pets/{$id}/location", ['latitude' => 16.40231, 'longitude' => 120.59604])->assertOk();
        $this->api($token, 'POST', "/pets/{$id}/photos", $this->image())->assertCreated();
        $this->api($token, 'PUT', "/pets/{$id}/modes/breeding", ['share_details' => true, 'details' => ['reproductive_status' => 'intact']])->assertOk();
        $this->api($token, 'PUT', "/pets/{$id}/modes/playdate")->assertOk();
        $this->api($token, 'PATCH', "/pets/{$id}", ['profile_status' => 'active'])->assertOk();

        return $id;
    }

    public function test_owner_journey_from_sign_up_to_deletion(): void
    {
        Event::listen(NotificationSent::class, function (NotificationSent $e) {
            if ($e->notification instanceof AuthCodeNotification) {
                $this->code = $e->notification->code;
            }
        });
        Storage::fake('local');
        $this->seed();

        $ana = $this->signUp('Ana');
        $ben = $this->signUp('Ben');
        $a = $this->activePet($ana, 'Bantay', 'male');
        $b = $this->activePet($ben, 'Brownie', 'female');
        $this->api($ana, 'POST', '/pets', ['name' => 'Second'])->assertCreated();
        $this->api($ana, 'GET', '/pets')->assertJsonCount(2, 'data');

        $staff = User::factory()->create();
        $this->artisan('staff:role', ['email' => $staff->email, 'role' => 'admin'])->assertSuccessful();
        $admin = $this->api(null, 'POST', '/admin/login', ['email' => $staff->email, 'password' => 'password'])->assertOk()->json('data.token');
        $decide = fn (string $path, string $action) => $this->api($admin, 'PATCH', "/admin{$path}", ['action' => $action, 'reason' => 'Checked.'])->assertOk();
        $discover = fn (string $token, string $pet, string $mode = 'breeding') => $this->api($token, 'GET', "/discovery?pet_id={$pet}&mode={$mode}")->assertOk();

        $discover($ana, $a)->assertJsonPath('data.0.id', $b)->assertJsonCount(0, 'data.0.photos');
        foreach ($this->api($admin, 'GET', '/admin/photos?status=pending')->assertJsonCount(2, 'data')->json('data') as $photo) {
            $decide("/photos/{$photo['id']}", 'approve_photo');
        }

        $record = $this->api($ben, 'POST', "/pets/{$b}/health-records", ['record_type' => 'vaccination', 'name' => 'Rabies', 'notes' => 'private note'])
            ->assertCreated()->json('data.health_records.0.id');
        $this->api($ben, 'PATCH', "/health-records/{$record}", ['share_summary' => true])->assertOk();
        $doc = $this->api($ben, 'POST', "/health-records/{$record}/documents", $this->image())->assertCreated()->json('data.health_records.0.documents.0.url');
        $this->api($ben, 'POST', "/pets/{$b}/verification-requests", ['health_record_id' => $record])
            ->assertCreated()->assertJsonPath('data.health_records.0.verification_status', 'submitted');
        $this->api($ana, 'GET', $doc)->assertNotFound();
        $this->api(null, 'GET', $doc)->assertUnauthorized();
        $decide('/verifications/'.$this->api($admin, 'GET', '/admin/verifications?status=open')->json('data.0.id'), 'verified');

        $found = $discover($ana, $a)
            ->assertJsonCount(1, 'data.0.photos')
            ->assertJsonPath('data.0.health_records.0.source', 'professionally_verified')
            ->assertJsonPath('data.0.compatibility.status', 'more_info')
            ->assertJsonStructure(['data' => [['compatibility' => ['factors', 'warnings', 'disclaimer']]]]);
        $this->assertNotEmpty($found->json('data.0.compatibility.factors'));
        foreach (['16.40', '120.59', '120.6', 'private note', 'documents', 'ben@example.com', '"rank"', '"score"'] as $hidden) {
            $this->assertStringNotContainsString($hidden, $found->getContent());
        }
        $this->api($ben, 'PUT', "/pets/{$b}/modes/playdate", ['is_active' => false])->assertOk();
        $discover($ana, $a, 'playdate')->assertJsonCount(0, 'data');

        $like = fn (string $token, string $from, string $to) => $this->api($token, 'POST', '/swipes', [
            'pet_id' => $from, 'target_pet_id' => $to, 'mode' => 'breeding', 'action' => 'like',
        ])->assertOk();
        $like($ana, $a, $b)->assertJsonPath('data.match', null);
        $match = $like($ben, $b, $a)->json('data.match.id');
        $like($ben, $b, $a)->assertJsonPath('data.match.id', $match);
        $this->assertDatabaseCount('matches', 1);
        $this->api($ana, 'GET', '/notifications')->assertJsonPath('data.alerts.0.type', 'new_match');

        $chat = "/conversations/{$match}/messages";
        $say = fn (string $token, string $body) => $this->api($token, 'POST', $chat, ['body' => $body, 'client_id' => (string) Str::uuid()]);
        $message = $say($ben, 'Send a deposit first.')->assertCreated()->json('data.id');
        $say($ana, 'Why?')->assertCreated();
        $this->api($this->signUp('Cara'), 'GET', $chat)->assertNotFound();

        $this->api($ana, 'POST', '/reports', ['subject_type' => 'pet', 'subject_id' => $b, 'reason' => 'fake_profile'])->assertCreated();
        $report = $this->api($ana, 'POST', '/reports', ['subject_type' => 'message', 'subject_id' => $message, 'reason' => 'scam'])->assertCreated()->json('data.id');
        $this->api($ana, 'POST', '/blocks', ['subject_type' => 'match', 'subject_id' => $match])->assertCreated();
        $say($ben, 'Hello?')->assertNotFound();
        $this->api($ben, 'GET', '/matches')->assertJsonCount(0, 'data');
        $discover($ben, $b)->assertJsonCount(0, 'data');

        $this->api($ana, 'GET', '/admin/reports')->assertUnauthorized();
        $decide("/reports/{$report}", 'suspend_account');
        $this->api($ben, 'GET', '/me')->assertUnauthorized();
        $decide('/accounts/'.User::firstWhere('email', 'ben@example.com')->id, 'restore');

        $ben = $this->api(null, 'POST', '/auth/login', ['email' => 'ben@example.com', 'password' => self::PASSWORD])->assertOk()->json('data.token');
        $this->api($ben, 'DELETE', '/me', ['password' => self::PASSWORD])->assertNoContent();
        $this->assertDatabaseMissing('users', ['email' => 'ben@example.com']);
        $this->assertDatabaseMissing('pets', ['id' => $b]);
        $this->assertDatabaseCount('messages', 0);
        $this->assertSame([], Storage::disk('local')->allFiles('health'));

        // Evidence and the audit trail outlive the account.
        $this->api($admin, 'GET', "/admin/reports/{$report}")->assertOk()->assertJsonPath('data.status', 'resolved');
        $logged = $this->api($admin, 'GET', '/admin/audit-logs')->collect('data')->pluck('action');
        foreach (['moderation.approve_photo', 'verification.verified', 'moderation.suspend_account', 'moderation.restore'] as $action) {
            $this->assertContains($action, $logged);
        }
    }
}

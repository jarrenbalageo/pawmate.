<?php

namespace Tests\Feature;

use App\Models\Message;
use App\Models\Pet;
use App\Models\User;
use App\Models\Verification;
use App\Notifications\DataExport;
use App\Notifications\UrgentReport;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Notifications\Events\NotificationSending;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DiscoveryTest extends TestCase
{
    use RefreshDatabase;

    private const API = '/api/v1';

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
        $this->seed();
    }

    private function owner(string $precision = 'approximate'): User
    {
        $user = User::factory()->create();
        foreach (config('pawmate.policies.required') + config('pawmate.policies.optional') as $type => $version) {
            $user->consents()->create(['type' => $type, 'policy_version' => $version, 'granted_at' => now()]);
        }
        $user->ownerProfile()->create(['display_name' => 'Sam', 'city_or_service_area' => 'Baguio', 'location_precision' => $precision]);

        return $user;
    }

    private function pet(string $name, array $attrs = [], array $details = [], ?User $owner = null, bool $share = true, string $species = 'dog'): Pet
    {
        $speciesId = DB::table('species')->where('slug', $species)->value('id');
        $pet = ($owner ?? $this->owner())->pets()->create($attrs + [
            'name' => $name, 'species_id' => $speciesId,
            'breed_id' => DB::table('breeds')->where('species_id', $speciesId)->orderBy('id')->value('id'),
            'sex' => 'female', 'date_of_birth' => today()->subYears(3)->toDateString(), 'age_confidence' => 'exact',
            'size_category' => 'medium', 'city_or_service_area' => 'Baguio',
            'temperament_tags' => ['calm'], 'activity_level' => 'moderate', 'bio' => 'Nice.',
        ]);
        foreach (['breeding', 'playdate', 'companion'] as $mode) {
            $pet->modes()->create(['mode' => $mode, 'is_active' => true, 'share_details' => $share, 'details' => $details]);
        }
        $pet->forceFill(['profile_status' => 'active'])->save();

        return $pet;
    }

    private function mine(array $details = []): Pet
    {
        $owner = $this->owner();
        Sanctum::actingAs($owner);

        return $this->pet('Mine', ['sex' => 'male'], $details, $owner);
    }

    private function discover(Pet $pet, string $mode = 'playdate')
    {
        return $this->getJson(self::API."/discovery?pet_id={$pet->id}&mode={$mode}");
    }

    private function names(Pet $pet, string $mode = 'playdate'): array
    {
        return $this->discover($pet, $mode)->assertOk()->collect('data')->pluck('name')->all();
    }

    public function test_visibility_rules(): void
    {
        $mine = $this->mine();
        $this->pet('Sibling', owner: $mine->owner);
        $this->pet('Cat', species: 'cat');
        $this->pet('Paused')->forceFill(['profile_status' => 'paused'])->save();
        $this->pet('Off')->modes()->update(['is_active' => false]);
        $this->pet('Banned')->owner->forceFill(['status' => 'banned'])->save();
        $this->pet('Far', ['city_or_service_area' => 'Davao']);
        $blocked = $this->pet('Blocked');
        DB::table('blocks')->insert(['id' => Str::uuid(), 'blocker_id' => $blocked->owner_id, 'blocked_id' => $mine->owner_id]);
        $ok = $this->pet('Ok', ['city_or_service_area' => ' baguio ']);

        $this->assertSame(['Ok'], $this->names($mine));
        $this->discover($ok)->assertNotFound();

        $mine->modes()->update(['is_active' => false]);
        $this->discover($mine)->assertConflict()->assertJsonPath('error.code', 'pet_not_discoverable');
    }

    public function test_location_is_coarsened_and_private(): void
    {
        $mine = $this->mine();
        $this->putJson(self::API."/pets/{$mine->id}/location", ['latitude' => 16.40231, 'longitude' => 120.59604])
            ->assertOk()->assertJsonPath('data.has_location', true)->assertJsonMissingPath('data.discovery_location');
        $this->assertSame('POINT(120.6 16.4)', DB::table('pets')->where('id', $mine->id)->selectRaw('ST_AsText(discovery_location) w')->value('w'));

        $this->pet('Near', ['city_or_service_area' => 'La Trinidad'])->setDiscoveryLocation(16.45, 120.6);
        $this->pet('Hidden', owner: $this->owner('city'))->setDiscoveryLocation(16.41, 120.6);
        $this->pet('Manila')->setDiscoveryLocation(14.6, 121.0);

        $found = $this->discover($mine)->assertOk()->assertJsonMissingPath('data.0.discovery_location')->collect('data')->keyBy('name');
        $this->assertEqualsCanonicalizing(['Near', 'Hidden'], $found->keys()->all());
        $this->assertSame(6, $found['Near']['distance_km']);
        $this->assertNull($found['Hidden']['distance_km']);

        $this->putJson(self::API."/pets/{$mine->id}/modes/playdate/preferences", ['max_distance_km' => 3])->assertOk();
        $this->assertSame(['Hidden'], $this->names($mine));
    }

    public function test_filters_and_ranking(): void
    {
        $mine = $this->mine(['availability' => ['weekends']]);
        $this->pet('Other', ['activity_level' => 'low', 'size_category' => 'giant'], ['availability' => ['weekday_mornings']]);
        $this->pet('Best', details: ['availability' => ['weekends']]);
        $this->pet('Private', details: ['availability' => ['weekends']], share: false);
        $url = self::API."/pets/{$mine->id}/modes/playdate/preferences";

        $this->assertSame('Best', $this->names($mine)[0]);

        $this->putJson($url, ['filters' => ['availability' => ['weekends']]])->assertOk();
        $this->assertSame(['Best'], $this->names($mine));
        $this->putJson($url, ['filters' => ['size_category' => ['giant'], 'breed_ids' => [$mine->breed_id]]])->assertOk();
        $this->assertSame(['Other'], $this->names($mine));
        $this->putJson($url, ['min_age_months' => 60])->assertOk();
        $this->assertSame([], $this->names($mine));
        $this->putJson(self::API."/pets/{$mine->id}/modes/companion/preferences", ['filters' => ['temperament_tags' => ['calm']]])->assertOk();
        $this->assertCount(3, $this->names($mine, 'companion'));

        $this->putJson($url, ['min_age_months' => 10, 'max_age_months' => 5])->assertUnprocessable();
        $this->putJson($url, ['filters' => ['socialization' => ['some']]])->assertUnprocessable();
    }

    public function test_breeding_gates_and_rules(): void
    {
        $mine = $this->mine(['reproductive_status' => 'intact']);
        $this->pet('SameSex', ['sex' => 'male']);
        $this->pet('Spayed', details: ['reproductive_status' => 'spayed_neutered'], share: false);
        $this->pet('Young', ['date_of_birth' => today()->subMonths(10)->toDateString()]);
        $this->pet('Unknown', ['sex' => 'unknown']);

        $this->assertEqualsCanonicalizing(['Young', 'Unknown'], $this->names($mine, 'breeding'));
        $this->discover($mine, 'breeding')
            ->assertJsonPath('data.0.compatibility.status', 'more_info')
            ->assertJsonPath('data.0.compatibility.warnings.0', 'Insufficient data for a breeding assessment.');

        $id = (string) Str::uuid();
        DB::table('eligibility_rules')->insert(['id' => $id, 'species_id' => $mine->species_id, 'key' => 'min_age_months', 'parameters' => '{"months":24}']);
        $this->assertCount(2, $this->names($mine, 'breeding'));

        DB::table('eligibility_rules')->where('id', $id)->update(['reviewed_by' => 'Test Reviewer', 'reviewed_at' => now()]);
        $this->assertSame(['Unknown'], $this->names($mine, 'breeding'));
    }

    public function test_only_shared_data_is_exposed(): void
    {
        $mine = $this->mine();
        $other = $this->pet('Other', details: ['play_style' => 'gentle', 'handling_notes' => 'secret note']);
        $record = $other->healthRecords()->create(['record_type' => 'vaccination', 'name' => 'Rabies', 'issuer' => 'Clinic', 'notes' => 'private']);
        Storage::disk('local')->put('a.jpg', 'x');
        $photo = $other->photos()->create(['path' => 'a.jpg']);
        $photoUrl = self::API."/discovery/pets/{$other->id}/photos/{$photo->id}";

        $this->discover($mine)
            ->assertJsonPath('data.0.details', ['play_style' => 'gentle'])
            ->assertJsonCount(0, 'data.0.health_records')
            ->assertJsonCount(0, 'data.0.photos')
            ->assertJsonMissingPath('data.0.date_of_birth')
            ->assertJsonMissingPath('data.0.owner.email');
        $this->get($photoUrl)->assertNotFound();
        $this->patchJson(self::API."/health-records/{$record->id}", ['share_summary' => true])->assertNotFound();

        $photo->forceFill(['moderation_status' => 'approved'])->save();
        Sanctum::actingAs($other->owner);
        $this->patchJson(self::API."/health-records/{$record->id}", ['share_summary' => true])
            ->assertOk()->assertJsonPath('data.health_records.0.share_summary', true);

        Sanctum::actingAs($mine->owner);
        $this->get($photoUrl)->assertOk();
        $this->discover($mine)->assertJsonPath('data.0.health_records.0.name', 'Rabies')
            ->assertJsonMissingPath('data.0.health_records.0.notes')
            ->assertJsonMissingPath('data.0.health_records.0.issuer');

        Sanctum::actingAs($other->owner);
        $this->deleteJson(self::API.'/consents/health_records')->assertOk();
        $this->patchJson(self::API."/health-records/{$record->id}", ['share_summary' => true])->assertForbidden();
        Sanctum::actingAs($mine->owner);
        $this->discover($mine)->assertJsonCount(0, 'data.0.health_records');
    }

    private function swipe(Pet $from, Pet $to, string $action = 'like', string $mode = 'playdate')
    {
        Sanctum::actingAs($from->owner);

        return $this->postJson(self::API.'/swipes', ['pet_id' => $from->id, 'target_pet_id' => $to->id, 'mode' => $mode, 'action' => $action]);
    }

    public function test_mutual_like_creates_one_match(): void
    {
        $a = $this->pet('A');
        $b = $this->pet('B');

        $this->swipe($a, $b)->assertOk()->assertJsonPath('data.match', null);
        $this->swipe($a, $b)->assertOk();
        $this->swipe($a, $b, 'pass')->assertConflict()->assertJsonPath('error.code', 'already_swiped');
        $this->assertSame([], $this->names($a));
        $this->getJson(self::API.'/matches')->assertJsonCount(0, 'data');

        $this->swipe($b, $a, 'like', 'companion')->assertJsonPath('data.match', null);
        $id = $this->swipe($b, $a)->assertOk()->assertJsonPath('data.match.candidate.name', 'A')->json('data.match.id');
        $this->swipe($b, $a)->assertJsonPath('data.match.id', $id);
        $this->assertDatabaseCount('matches', 1);

        $this->getJson(self::API.'/matches?mode=playdate')->assertJsonPath('data.0.pet.name', 'B');
        $this->getJson(self::API.'/matches?mode=companion')->assertJsonCount(0, 'data');

        Sanctum::actingAs($a->owner);
        $this->getJson(self::API."/matches/{$id}")->assertOk()->assertJsonPath('data.candidate.name', 'B');

        $b->forceFill(['profile_status' => 'paused'])->save();
        $this->getJson(self::API.'/matches')->assertJsonCount(0, 'data');
        $this->getJson(self::API."/matches/{$id}")->assertNotFound();
        $b->forceFill(['profile_status' => 'active'])->save();
        $this->getJson(self::API.'/matches')->assertJsonCount(1, 'data');

        Sanctum::actingAs($this->owner());
        $this->getJson(self::API."/matches/{$id}")->assertNotFound();
        $this->postJson(self::API."/matches/{$id}/unmatch")->assertNotFound();

        Sanctum::actingAs($a->owner);
        $this->postJson(self::API."/matches/{$id}/unmatch")->assertNoContent();
        $this->postJson(self::API."/matches/{$id}/unmatch")->assertNoContent();
        $this->getJson(self::API.'/matches')->assertJsonCount(0, 'data');
        $this->assertSame([], $this->names($a));
        $this->swipe($b, $a)->assertJsonPath('data.match', null);
    }

    public function test_swipes_respect_eligibility(): void
    {
        $a = $this->pet('A');
        $b = $this->pet('B');
        $this->swipe($a, $b, 'like', 'breeding')->assertNotFound()->assertJsonPath('error.code', 'candidate_unavailable');
        $this->swipe($a, $this->pet('Cat', species: 'cat'))->assertNotFound();
        $this->postJson(self::API.'/swipes', ['pet_id' => $b->id, 'target_pet_id' => $a->id, 'mode' => 'playdate', 'action' => 'like'])->assertNotFound();

        $this->swipe($a, $b);
        $this->swipe($b, $a, 'pass')->assertJsonPath('data.match', null);
        $this->assertDatabaseCount('matches', 0);

        $a->modes()->update(['is_active' => false]);
        $this->swipe($a, $b, 'like', 'companion')->assertConflict();
    }

    public function test_demo_seeder_likes_real_pets(): void
    {
        $real = $this->pet('Real');
        $this->seed(DemoSeeder::class);
        $likes = DB::table('swipes')->where('target_pet_id', $real->id)->count();
        $this->assertGreaterThan(0, $likes);
        $this->seed(DemoSeeder::class);
        $this->assertDatabaseCount('swipes', $likes);
    }

    private function matched(): array
    {
        $a = $this->pet('A');
        $b = $this->pet('B');
        $this->swipe($a, $b);
        $id = $this->swipe($b, $a)->json('data.match.id');

        return [$a, $b, $id];
    }

    private function say(Pet $from, string $match, string $body = 'Hello', ?string $client = null)
    {
        Sanctum::actingAs($from->owner);

        return $this->postJson(self::API."/conversations/{$match}/messages", ['body' => $body, 'client_id' => $client ?? (string) Str::uuid()]);
    }

    public function test_messaging_flow(): void
    {
        [$a, $b, $id] = $this->matched();
        $url = self::API."/conversations/{$id}";
        $this->getJson(self::API.'/conversations')->assertJsonPath('data.0.last_message', null);

        Sanctum::actingAs($a->owner);
        $this->getJson(self::API.'/notifications')->assertJsonPath('data.alerts.0.type', 'new_match');
        $this->postJson(self::API.'/notifications/read')->assertNoContent();
        $this->getJson(self::API.'/notifications')->assertJsonCount(0, 'data.alerts');

        $client = (string) Str::uuid();
        $first = $this->say($a, $id, 'One', $client)->assertCreated()->json('data.id');
        $this->say($a, $id, 'One', $client)->assertOk()->assertJsonPath('data.id', $first);
        $this->say($a, $id, 'Two')->assertCreated();
        $this->say($a, $id, '   ')->assertUnprocessable();

        Sanctum::actingAs($b->owner);
        $this->getJson(self::API.'/notifications')->assertJsonCount(1, 'data.alerts')
            ->assertJsonPath('data.alerts.0.type', 'new_message')->assertJsonPath("data.unread.{$id}", 2);
        $this->getJson(self::API.'/conversations')->assertJsonPath('data.0.unread', 2)->assertJsonPath('data.0.last_message.body', 'Two');
        $this->getJson("{$url}/messages")->assertJsonPath('data.0.body', 'Two')->assertJsonPath('data.1.client_id', null);
        $this->getJson("{$url}/messages?before={$first}")->assertJsonCount(0, 'data');
        $this->postJson("{$url}/read")->assertNoContent();
        $this->getJson(self::API.'/notifications')->assertJsonCount(0, 'data.alerts')->assertJsonPath('data.unread', []);

        Sanctum::actingAs($a->owner);
        $this->getJson("{$url}/messages")->assertJsonPath('data.0.read', true);

        Sanctum::actingAs($this->owner());
        $this->getJson("{$url}/messages")->assertNotFound();
        $this->postJson("{$url}/read")->assertNotFound();

        DB::table('blocks')->insert(['id' => Str::uuid(), 'blocker_id' => $b->owner_id, 'blocked_id' => $a->owner_id]);
        $this->say($a, $id)->assertNotFound();
        $this->getJson(self::API.'/conversations')->assertJsonCount(0, 'data');
    }

    public function test_messages_paginate_backwards(): void
    {
        [$a, , $id] = $this->matched();
        $this->say($a, $id, '0');
        $conversation = DB::table('conversations')->value('id');
        foreach (range(1, 34) as $i) {
            Message::create(['conversation_id' => $conversation, 'sender_id' => $a->owner_id, 'body' => "$i"]);
        }
        $url = self::API."/conversations/{$id}/messages";
        $page = $this->getJson($url)->assertJsonCount(30, 'data')->assertJsonPath('has_more', true)->assertJsonPath('data.0.body', '34');
        $this->getJson($url.'?before='.$page->json('data.29.id'))->assertJsonCount(5, 'data')->assertJsonPath('has_more', false);
    }

    public function test_push_is_sent_and_tied_to_the_session(): void
    {
        $key = openssl_pkey_new(['private_key_bits' => 2048]);
        openssl_pkey_export($key, $pem);
        $file = tempnam(sys_get_temp_dir(), 'fcm');
        file_put_contents($file, json_encode(['project_id' => 'demo', 'client_email' => 'x@demo', 'private_key' => $pem]));
        config(['pawmate.push.credentials' => $file]);
        Http::fake(['oauth2.googleapis.com/*' => Http::response(['access_token' => 't']), 'fcm.googleapis.com/*' => Http::response([], 404)]);

        $a = $this->pet('A');
        $b = $this->pet('B');
        $this->swipe($a, $b);
        $this->app['auth']->forgetGuards();
        $auth = ['Authorization' => 'Bearer '.$a->owner->createToken('t')->plainTextToken];
        $this->postJson(self::API.'/device-tokens', ['token' => 'device', 'platform' => 'android'], $auth)->assertNoContent();

        $this->app['auth']->forgetGuards();
        $this->withHeaders(['Authorization' => '']);
        $this->swipe($b, $a)->assertOk();
        Http::assertSent(fn ($r) => str_contains($r->url(), 'fcm.googleapis.com') && $r['message']['fid'] === 'device');
        $this->assertDatabaseCount('device_tokens', 0);
        unlink($file);

        $this->app['auth']->forgetGuards();
        $this->postJson(self::API.'/device-tokens', ['token' => 'device', 'platform' => 'android'], $auth)->assertNoContent();
        $this->postJson(self::API.'/auth/logout', [], $auth)->assertNoContent();
        $this->assertDatabaseCount('device_tokens', 0);
    }

    private function upload(string $record)
    {
        return $this->postJson(self::API."/health-records/{$record}/documents", ['photo' => UploadedFile::fake()->image('doc.jpg', 400, 400)]);
    }

    private function review(string $decision, User $reviewer, array $extra = [])
    {
        return $this->artisan('verification:review', [
            'id' => Verification::latest()->orderByDesc('id')->value('id'), 'decision' => $decision,
            '--reviewer' => $reviewer->email, '--reason' => 'Checked the document.',
        ] + $extra);
    }

    public function test_health_documents_and_verification(): void
    {
        $viewer = $this->mine();
        $pet = $this->pet('Other');
        $record = $pet->healthRecords()->create(['record_type' => 'vaccination', 'name' => 'Rabies', 'recorded_on' => '2026-01-01']);
        $record->forceFill(['share_summary' => true])->save();
        $pet->photos()->make(['path' => 'a.jpg'])->forceFill(['moderation_status' => 'approved'])->save();
        $url = self::API."/health-records/{$record->id}";
        $submit = fn () => $this->postJson(self::API."/pets/{$pet->id}/verification-requests", ['health_record_id' => $record->id]);
        $reviewer = User::factory()->create();
        $reviewer->forceFill(['role' => 'reviewer'])->save();
        $at = 'data.health_records.0.';

        Sanctum::actingAs($pet->owner);
        $submit()->assertJsonPath('error.code', 'document_required');
        $doc = self::API.$this->upload($record->id)->assertCreated()->assertJsonPath($at.'source', 'document_uploaded')->json($at.'documents.0.url');
        $this->assertStringContainsString('no-store', $this->get($doc)->assertOk()->headers->get('Cache-Control'));
        $submit()->assertCreated()->assertJsonPath($at.'verification_status', 'submitted');
        $submit()->assertStatus(409);
        // Saving unchanged details keeps the request.
        $this->patchJson($url, ['name' => 'Rabies', 'recorded_on' => '2026-01-01', 'issuer' => null])->assertJsonPath($at.'verification_status', 'submitted');

        $this->artisan('verification:review')->expectsOutputToContain('Rabies')->assertSuccessful();
        $this->review('verified', $viewer->owner)->assertFailed();
        $this->review('verified', $reviewer, ['--expires' => today()->addDays(10)->toDateString()])->assertSuccessful();
        $this->assertDatabaseHas('audit_logs', ['action' => 'verification.verified', 'actor_id' => $reviewer->id]);
        $this->getJson(self::API."/pets/{$pet->id}")->assertJsonPath($at.'review.reason', 'Checked the document.');

        Sanctum::actingAs($viewer->owner);
        $this->getJson($doc)->assertNotFound();
        $this->deleteJson($doc)->assertNotFound();
        $this->upload($record->id)->assertNotFound();
        $this->discover($viewer)->assertJsonPath('data.0.health_records.0.source', 'professionally_verified')
            ->assertJsonMissingPath('data.0.health_records.0.documents')->assertJsonMissingPath('data.0.health_records.0.review')
            ->assertJsonMissingPath('data.0.health_records.0.verification_status');

        $this->travel(12)->days();
        $this->discover($viewer)->assertJsonPath('data.0.health_records.0.source', 'document_uploaded');
        Sanctum::actingAs($pet->owner);
        $this->getJson(self::API."/pets/{$pet->id}")->assertJsonPath($at.'verification_status', 'expired');

        $submit()->assertCreated();
        $this->review('verified', $reviewer)->assertSuccessful();
        $this->review('revoked', $reviewer)->assertSuccessful();
        Sanctum::actingAs($viewer->owner);
        $this->discover($viewer)->assertJsonPath('data.0.health_records.0.source', 'owner_provided');

        Sanctum::actingAs($pet->owner);
        $this->patchJson($url, ['name' => 'Rabies booster'])->assertJsonPath($at.'verification_status', 'not_submitted')->assertJsonPath($at.'review', null);
        $this->upload($record->id)->assertCreated();
        $this->upload($record->id)->assertCreated();
        $this->upload($record->id)->assertJsonPath('error.code', 'document_limit');

        $submit()->assertCreated();
        $this->deleteJson(self::API.'/consents/health_records')->assertOk();
        $this->assertSame(0, Verification::whereIn('status', Verification::OPEN)->count());
        $this->upload($record->id)->assertForbidden();
        $this->patchJson($url, ['name' => 'x'])->assertForbidden();
        $this->deleteJson($doc)->assertJsonCount(2, $at.'documents');
        $this->assertCount(2, Storage::disk('local')->allFiles('health'));

        $this->deleteJson(self::API."/pets/{$pet->id}")->assertNoContent();
        $this->assertSame([], Storage::disk('local')->allFiles('health'));
    }

    public function test_deleting_a_record_removes_its_files(): void
    {
        $pet = $this->mine();
        $record = $pet->healthRecords()->create(['record_type' => 'other', 'name' => 'X']);
        $this->upload($record->id)->assertCreated();
        $this->deleteJson(self::API."/pets/{$pet->id}/health-records/{$record->id}")->assertOk();
        $this->assertSame([], Storage::disk('local')->allFiles('health'));
    }

    private function reportOn(string $type, string $id, array $extra = [])
    {
        return $this->postJson(self::API.'/reports', $extra + ['subject_type' => $type, 'subject_id' => $id, 'reason' => 'scam']);
    }

    public function test_blocking_hides_both_sides_and_ends_matches(): void
    {
        [$a, $b, $id] = $this->matched();
        $sibling = $this->pet('C', owner: $a->owner);
        $this->postJson(self::API.'/blocks', ['subject_type' => 'pet', 'subject_id' => $b->id])->assertNotFound();

        $block = $this->postJson(self::API.'/blocks', ['subject_type' => 'match', 'subject_id' => $id])->assertCreated()->json('data.id');
        $this->postJson(self::API.'/blocks', ['subject_type' => 'match', 'subject_id' => $id])->assertOk();
        $this->getJson(self::API.'/blocks')->assertJsonCount(1, 'data')->assertJsonPath('data.0.display_name', 'Sam');
        $this->assertSame([], $this->names($b));
        $this->assertDatabaseHas('matches', ['id' => $id, 'end_reason' => 'blocked']);

        Sanctum::actingAs($a->owner);
        $this->assertSame([], $this->names($sibling));
        $this->say($a, $id)->assertNotFound();
        $this->deleteJson(self::API."/blocks/{$block}")->assertNotFound();

        Sanctum::actingAs($b->owner);
        $this->deleteJson(self::API."/blocks/{$block}")->assertNoContent();
        $this->assertSame(['C'], $this->names($b));
        $this->getJson(self::API."/matches/{$id}")->assertNotFound();
    }

    public function test_reports_and_moderation(): void
    {
        [$a, $b, $id] = $this->matched();
        $message = $this->say($a, $id, 'Send money')->json('data.id');
        $this->reportOn('message', $message)->assertNotFound();
        $this->mine();
        $this->reportOn('message', $message)->assertNotFound();
        $this->reportOn('match', $id)->assertNotFound();

        Sanctum::actingAs($b->owner);
        $this->reportOn('pet', $a->id)->assertCreated();
        $this->reportOn('pet', $a->id)->assertOk();
        $report = $this->reportOn('message', $message, ['reason' => 'animal_abuse', 'block' => true])->assertCreated()->json('data.id');
        $this->assertDatabaseHas('reports', ['id' => $report, 'priority' => 'urgent']);
        $this->assertDatabaseHas('blocks', ['blocker_id' => $b->owner_id, 'blocked_id' => $a->owner_id]);
        $this->artisan('reports:review')->expectsOutputToContain('Send money')->assertSuccessful();

        $moderator = User::factory()->create();
        $act = fn (string $action, ?string $r = null) => $this->artisan('reports:review', [
            'id' => $r ?? $report, 'action' => $action, '--moderator' => $moderator->email, '--reason' => 'Reviewed.',
        ]);
        $act('ban_account')->assertFailed();
        $moderator->forceFill(['role' => 'moderator'])->save();

        $act('suspend_pet')->assertSuccessful();
        $this->assertSame('suspended', $a->fresh()->profile_status);
        $act('dismiss')->assertFailed();
        $act('restore')->assertSuccessful();
        $this->assertSame('paused', $a->fresh()->profile_status);

        $a->owner->createToken('t');
        $other = DB::table('reports')->where('subject_type', 'pet')->value('id');
        $act('ban_account', $other)->assertSuccessful();
        $this->assertSame('banned', $a->owner->fresh()->status);
        $this->assertDatabaseCount('personal_access_tokens', 0);
        $this->assertDatabaseCount('moderation_actions', 3);
        $this->assertDatabaseHas('audit_logs', ['action' => 'moderation.ban_account', 'actor_id' => $moderator->id]);
    }

    public function test_account_export_and_deletion(): void
    {
        [$a, $b, $id] = $this->matched();
        $this->say($a, $id, 'From A');
        $this->say($b, $id, 'From B');
        $this->reportOn('match', $id)->assertCreated();
        $b->setDiscoveryLocation(16.4, 120.6);
        $record = $b->healthRecords()->create(['record_type' => 'other', 'name' => 'X']);
        $this->upload($record->id)->assertCreated();
        $b->owner->createToken('t');

        Notification::fake();
        $this->postJson(self::API.'/me/export')->assertNoContent();
        Notification::assertSentTo($b->owner, DataExport::class, function (DataExport $n) use ($b) {
            $json = $n->toMail($b->owner)->rawAttachments[0]['data'];

            return str_contains($json, 'From B') && ! str_contains($json, 'From A')
                && $n->data['pets'][0]['approximate_location']['latitude'] == 16.4;
        });

        $this->deleteJson(self::API.'/me', ['password' => 'wrong'])->assertUnprocessable()->assertJsonPath('error.code', 'incorrect_password');
        $this->deleteJson(self::API.'/me', ['password' => 'password'])->assertNoContent();

        $this->assertNull(User::find($b->owner_id));
        $this->assertNotNull($a->fresh());
        foreach (['matches', 'messages', 'notifications', 'personal_access_tokens', 'health_records'] as $table) {
            $this->assertDatabaseCount($table, 0);
        }
        $this->assertDatabaseHas('reports', ['reporter_id' => null]);
        $this->assertSame([], Storage::disk('local')->allFiles('health'));
    }

    private function staff(string $role): array
    {
        $user = User::factory()->create();
        $user->forceFill(['role' => $role])->save();
        $this->app['auth']->forgetGuards();
        $token = $this->postJson(self::API.'/admin/login', ['email' => $user->email, 'password' => 'password'])->assertOk()->json('data.token');

        return ['Authorization' => "Bearer {$token}"];
    }

    private function admin(array $as, string $method, string $path, array $body = [])
    {
        $this->app['auth']->forgetGuards();

        return $this->json($method, self::API.'/admin'.$path, $body, $as);
    }

    public function test_admin_access_is_limited_by_role(): void
    {
        $owner = $this->owner();
        $this->postJson(self::API.'/admin/login', ['email' => $owner->email, 'password' => 'password'])->assertUnauthorized();
        $this->artisan('staff:role', ['email' => $owner->email, 'role' => 'admin'])->assertSuccessful();
        $this->admin(['Authorization' => 'Bearer '.$owner->createToken('mobile')->plainTextToken], 'GET', '/me')->assertUnauthorized();

        $reviewer = $this->staff('reviewer');
        $this->admin($reviewer, 'GET', '/overview')->assertExactJson(['data' => ['pending_verifications' => 0]]);
        $this->admin($reviewer, 'GET', '/reports')->assertForbidden();
        $moderator = $this->staff('moderator');
        $this->admin($moderator, 'GET', '/verifications')->assertForbidden();
        $this->admin($moderator, 'GET', '/audit-logs')->assertForbidden();
        $this->admin($moderator, 'PATCH', "/accounts/{$owner->id}", ['action' => 'ban_account', 'reason' => 'x'])->assertForbidden();

        $this->admin($this->staff('admin'), 'GET', '/audit-logs?status=staff&q=role')->assertJsonPath('meta.total', 1);
        $this->admin($reviewer, 'POST', '/logout')->assertNoContent();
        $this->admin($reviewer, 'GET', '/me')->assertUnauthorized();
        $this->travel(9)->hours();
        $this->admin($moderator, 'GET', '/me')->assertUnauthorized();
    }

    public function test_admin_moderation(): void
    {
        [$a, $b, $id] = $this->matched();
        $report = $this->reportOn('match', $id, ['reason' => 'animal_abuse'])->json('data.id');
        $photo = $a->photos()->create(['path' => 'a.jpg']);
        $as = $this->staff('moderator');
        $do = fn (string $path, string $action) => $this->admin($as, 'PATCH', $path, ['action' => $action, 'reason' => 'Checked.']);

        $this->admin($as, 'GET', '/overview')->assertJsonPath('data.urgent_reports', 1)->assertJsonPath('data.pending_photos', 1);
        $this->admin($as, 'GET', '/reports?status=urgent&q=sam')->assertJsonPath('data.0.id', $report);
        $this->admin($as, 'PATCH', "/reports/{$report}", ['action' => 'dismiss'])->assertUnprocessable();
        $do("/reports/{$report}", 'suspend_pet')->assertOk()->assertJsonPath('data.actions', ['restore'])->assertJsonPath('data.history.0.action', 'suspend_pet');
        $do("/pets/{$a->id}", 'restore')->assertJsonPath('data.status', 'paused');
        $this->admin($as, 'GET', "/reports/{$report}")->assertJsonPath('data.actions', []);

        $this->admin($as, 'GET', '/accounts?q='.$a->owner->email)->assertJsonPath('meta.total', 1);
        $do("/accounts/{$a->owner_id}", 'suspend_account')->assertJsonPath('data.status', 'suspended');
        $do("/accounts/{$a->owner_id}", 'suspend_account')->assertConflict();
        $this->admin($as, 'GET', '/pets?status=paused')->assertJsonPath('data.0.id', $a->id);

        $this->admin($as, 'GET', '/photos?status=pending')->assertJsonPath('data.0.pet.id', $a->id);
        $do("/photos/{$photo->id}", 'approve_photo')->assertJsonPath('data.status', 'approved');
        $this->assertDatabaseHas('audit_logs', ['action' => 'moderation.approve_photo', 'subject_id' => $photo->id]);
    }

    public function test_admin_verification(): void
    {
        $pet = $this->mine();
        $record = $pet->healthRecords()->create(['record_type' => 'vaccination', 'name' => 'Rabies']);
        $this->upload($record->id)->assertCreated();
        $this->postJson(self::API."/pets/{$pet->id}/verification-requests", ['health_record_id' => $record->id])->assertCreated();
        $as = $this->staff('reviewer');

        $url = '/verifications/'.$this->admin($as, 'GET', '/verifications?status=open&q=rab')->assertOk()->json('data.0.id');
        $doc = $this->admin($as, 'GET', $url)->assertJsonPath('data.actions', ['verified', 'rejected'])->json('data.documents.0.url');
        $this->admin($as, 'GET', $doc)->assertOk();
        $this->assertDatabaseHas('audit_logs', ['action' => 'verification.document_viewed']);

        $this->admin($as, 'PATCH', $url, ['action' => 'verified', 'reason' => 'Matches.', 'expires' => today()->addYear()->toDateString()])
            ->assertOk()->assertJsonPath('data.actions', ['revoked']);
        $this->admin($as, 'GET', '/verifications?status=verified')->assertJsonPath('meta.total', 1);

        $pet->owner->consents()->where('type', 'health_records')->update(['withdrawn_at' => now()]);
        $this->admin($as, 'GET', $url)->assertJsonPath('data.documents', []);
        $this->admin($as, 'GET', $doc)->assertNotFound();
    }

    private function staffUser(string $role, string $status = 'active'): User
    {
        $user = User::factory()->create()->forceFill(['role' => $role, 'status' => $status]);
        $user->save();

        return $user;
    }

    public function test_urgent_reports_alert_uninvolved_staff(): void
    {
        Notification::fake();
        $moderator = $this->staffUser('moderator');
        $admin = $this->staffUser('admin');
        $this->staffUser('reviewer');
        $this->staffUser('moderator', 'suspended');
        $other = $this->pet('Secretname');
        $other->owner->forceFill(['role' => 'moderator'])->save();
        $this->mine()->owner->forceFill(['role' => 'admin'])->save();

        $this->reportOn('pet', $this->pet('Calm')->id)->assertCreated();
        Notification::assertNothingSent();

        $id = $this->reportOn('pet', $other->id, ['reason' => 'animal_abuse', 'details' => 'Private details'])->assertCreated()->json('data.id');
        $this->reportOn('pet', $other->id, ['reason' => 'animal_abuse'])->assertOk();
        Notification::assertSentTimes(UrgentReport::class, 2);
        Notification::assertSentTo([$moderator, $admin], UrgentReport::class, function (UrgentReport $n) use ($id, $admin) {
            $mail = $n->toMail($admin);
            $text = $mail->subject.implode(' ', $mail->introLines);

            return str_ends_with($mail->actionUrl, "/open/{$id}") && ! str_contains($text, 'Secretname') && ! str_contains($text, 'Private');
        });
    }

    public function test_failed_alert_keeps_the_report(): void
    {
        $this->staffUser('moderator');
        $other = $this->pet('Other');
        $this->mine();
        Event::listen(NotificationSending::class, fn () => throw new \RuntimeException('Mail is down'));
        Log::spy();

        $this->reportOn('pet', $other->id, ['reason' => 'animal_abuse'])->assertCreated();
        $this->assertDatabaseCount('reports', 1);
        Log::shouldHaveReceived('error')->once();
    }

    public function test_owners_hear_about_review_decisions(): void
    {
        $pet = $this->mine();
        $record = $pet->healthRecords()->create(['record_type' => 'vaccination', 'name' => 'Rabies']);
        $this->upload($record->id)->assertCreated();
        $this->postJson(self::API."/pets/{$pet->id}/verification-requests", ['health_record_id' => $record->id])->assertCreated();
        $reviewer = $this->staffUser('reviewer');
        $alerts = fn () => $this->getJson(self::API.'/notifications')->assertOk();

        $this->review('verified', $reviewer)->assertSuccessful();
        $res = $alerts()->assertJsonPath('data.alerts.0.type', 'review_decided')
            ->assertJsonPath('data.alerts.0.pet_id', $pet->id)->assertJsonPath('data.alerts.0.record_id', $record->id);
        $this->assertStringNotContainsString('Rabies', $res->getContent());
        $this->assertStringNotContainsString('Checked the document', $res->getContent());
        $this->postJson(self::API.'/notifications/read')->assertNoContent();

        $as = $this->staff('reviewer');
        $this->admin($as, 'PATCH', '/verifications/'.Verification::value('id'), ['action' => 'revoked', 'reason' => 'Wrong pet.'])->assertOk();
        $this->app['auth']->forgetGuards();
        Sanctum::actingAs($pet->owner);
        $alerts()->assertJsonCount(1, 'data.alerts');

        $this->deleteJson(self::API."/pets/{$pet->id}/health-records/{$record->id}")->assertOk();
        $alerts()->assertJsonCount(0, 'data.alerts');
    }

    public function test_demo_seeder_is_idempotent(): void
    {
        $this->seed(DemoSeeder::class);
        $count = Pet::count();
        $this->seed(DemoSeeder::class);
        $this->assertSame($count, Pet::count());
        $this->assertDatabaseCount('reports', 3);
        $this->assertSame(3, DB::table('pet_photos')->where('moderation_status', 'pending')->count());
        $this->assertSame(3, Verification::whereIn('status', Verification::OPEN)->count());
        $this->assertSame(1, Verification::where('status', 'verified')->count());

        $demo = User::where('email', 'demo@example.com')->first();
        Sanctum::actingAs($demo);
        $pet = $demo->pets()->where('name', 'Kiko')->first();
        $this->assertSame([], $pet->missingFields());
        foreach (['breeding', 'playdate', 'companion'] as $mode) {
            $this->assertNotEmpty($this->names($pet, $mode));
        }
    }
}

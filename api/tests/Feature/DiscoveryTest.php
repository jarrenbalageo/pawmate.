<?php

namespace Tests\Feature;

use App\Models\Pet;
use App\Models\User;
use Database\Seeders\DemoSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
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

    public function test_demo_seeder_is_idempotent(): void
    {
        $this->seed(DemoSeeder::class);
        $count = Pet::count();
        $this->seed(DemoSeeder::class);
        $this->assertSame($count, Pet::count());

        $demo = User::where('email', 'demo@example.com')->first();
        Sanctum::actingAs($demo);
        $pet = $demo->pets()->where('name', 'Kiko')->first();
        $this->assertSame([], $pet->missingFields());
        foreach (['breeding', 'playdate', 'companion'] as $mode) {
            $this->assertNotEmpty($this->names($pet, $mode));
        }
    }
}

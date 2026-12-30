<?php

namespace Tests\Feature;

use App\Models\Pet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProfileTest extends TestCase
{
    use RefreshDatabase;

    private const API = '/api/v1';

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');
        $this->seed();
    }

    private function owner(bool $profile = true): User
    {
        $user = User::factory()->create();
        foreach (config('pawmate.policies.required') as $type => $version) {
            $user->consents()->create(['type' => $type, 'policy_version' => $version, 'granted_at' => now()]);
        }
        if ($profile) {
            $user->ownerProfile()->create(['display_name' => 'Sam', 'city_or_service_area' => 'Cebu City']);
        }
        Sanctum::actingAs($user);

        return $user;
    }

    private function photo(): UploadedFile
    {
        return UploadedFile::fake()->image('pet.png', 600, 400);
    }

    private function newPet(): string
    {
        return $this->postJson(self::API.'/pets', ['name' => 'Bantay'])->assertCreated()->json('data.id');
    }

    private function complete(string $id): void
    {
        $dog = DB::table('species')->where('slug', 'dog')->value('id');
        $this->patchJson(self::API."/pets/{$id}", [
            'species_id' => $dog,
            'breed_id' => DB::table('breeds')->where('species_id', $dog)->value('id'),
            'sex' => 'male', 'date_of_birth' => '2022-05-01', 'age_confidence' => 'estimated',
            'size_category' => 'medium', 'temperament_tags' => ['calm'], 'activity_level' => 'moderate', 'bio' => 'Friendly.',
        ])->assertOk();
        $this->post(self::API."/pets/{$id}/photos", ['photo' => $this->photo()])->assertCreated();
        $this->putJson(self::API."/pets/{$id}/modes/playdate", ['details' => ['availability' => ['weekends']]])->assertOk();
    }

    public function test_owner_profile_and_photo(): void
    {
        Sanctum::actingAs(User::factory()->create());
        $this->patchJson(self::API.'/me', [])->assertForbidden()->assertJsonPath('error.code', 'consent_required');

        $this->owner(false);
        $this->getJson(self::API.'/me')->assertJsonPath('data.profile', null);
        $this->postJson(self::API.'/pets', ['name' => 'X'])->assertConflict();
        $this->patchJson(self::API.'/me', ['display_name' => 'Sam'])->assertUnprocessable();
        $this->patchJson(self::API.'/me', ['display_name' => 'Sam', 'city_or_service_area' => 'Davao', 'identity_status' => 'verified'])
            ->assertOk()
            ->assertJsonPath('data.profile.location_precision', 'city')
            ->assertJsonPath('data.profile.identity_status', 'not_submitted');
        $this->patchJson(self::API.'/me', ['location_precision' => 'approximate'])->assertJsonPath('data.profile.display_name', 'Sam');

        $this->post(self::API.'/me/photo', ['photo' => $this->photo()])->assertOk();
        $this->post(self::API.'/me/photo', ['photo' => $this->photo()])->assertOk();
        $this->assertCount(1, Storage::disk('local')->allFiles());
        $this->get(self::API.'/me/photo')->assertOk()->assertHeader('Content-Type', 'image/jpeg');
        $this->deleteJson(self::API.'/me/photo')->assertJsonPath('data.profile.photo_url', null);
        $this->assertCount(0, Storage::disk('local')->allFiles());
    }

    public function test_pet_lifecycle(): void
    {
        $this->owner();
        $this->getJson(self::API.'/pet-options')->assertOk()->assertJsonCount(2, 'data.species');

        $id = $this->newPet();
        $this->getJson(self::API."/pets/{$id}")
            ->assertJsonPath('data.profile_status', 'draft')
            ->assertJsonPath('data.city_or_service_area', 'Cebu City')
            ->assertJsonMissingPath('data.discovery_location');
        $this->patchJson(self::API."/pets/{$id}", ['profile_status' => 'active'])
            ->assertUnprocessable()->assertJsonPath('error.code', 'profile_incomplete');

        $this->complete($id);
        $this->patchJson(self::API."/pets/{$id}", ['profile_status' => 'active'])
            ->assertOk()->assertJsonPath('data.completeness', 100);
        $this->patchJson(self::API."/pets/{$id}", ['profile_status' => 'paused'])->assertJsonPath('data.profile_status', 'paused');
        $this->patchJson(self::API."/pets/{$id}", ['profile_status' => 'active'])->assertOk();

        $photo = $this->getJson(self::API.'/pets')->assertJsonCount(1, 'data')->json('data.0.photos.0');
        $this->assertSame('pending', $photo['moderation_status']);
        $this->get(self::API.$photo['thumbnail_url'])->assertOk();
        $this->deleteJson(self::API.$photo['url'])->assertJsonPath('data.profile_status', 'draft');

        $this->post(self::API."/pets/{$id}/photos", ['photo' => $this->photo()])->assertCreated();
        $this->deleteJson(self::API."/pets/{$id}")->assertNoContent();
        $this->assertCount(0, Storage::disk('local')->allFiles());
    }

    public function test_pet_validation(): void
    {
        $this->owner();
        $url = self::API.'/pets/'.$this->newPet();
        $dog = DB::table('species')->where('slug', 'dog')->value('id');
        $cat = DB::table('species')->where('slug', 'cat')->value('id');
        $catBreed = DB::table('breeds')->where('species_id', $cat)->value('id');

        $this->patchJson($url, ['species_id' => $dog, 'breed_id' => $catBreed])->assertUnprocessable();
        $this->patchJson($url, ['species_id' => 'abc', 'breed_id' => 1])->assertUnprocessable();
        $this->patchJson($url, ['date_of_birth' => now()->addDay()->toDateString()])->assertUnprocessable();
        $this->patchJson($url, ['age_confidence' => 'estimated'])->assertUnprocessable();
        $this->patchJson($url, ['profile_status' => 'suspended'])->assertUnprocessable();
        $this->patchJson($url, ['age_confidence' => 'unknown'])->assertJsonPath('data.age_confidence', 'unknown');

        $this->patchJson($url, ['species_id' => $cat, 'breed_id' => $catBreed])->assertOk();
        $this->patchJson($url, ['species_id' => $dog])->assertJsonPath('data.breed_id', null);
        $this->patchJson($url, ['breed_name' => 'Mixed'])->assertJsonPath('data.breed_name', 'Mixed');

        $this->post($url.'/photos', ['photo' => UploadedFile::fake()->create('x.pdf', 10, 'application/pdf')])->assertUnprocessable();
        $this->getJson(self::API.'/pets/not-a-uuid')->assertNotFound();
    }

    public function test_modes_are_independent(): void
    {
        $this->owner();
        $url = self::API.'/pets/'.$this->newPet().'/modes';

        $this->putJson("{$url}/breeding", ['details' => ['reproductive_status' => 'intact', 'family_history' => null]])
            ->assertOk()->assertJsonCount(1, 'data.modes')->assertJsonPath('data.modes.0.details', ['reproductive_status' => 'intact']);
        $this->putJson("{$url}/playdate", [])->assertJsonCount(2, 'data.modes');
        $this->putJson("{$url}/breeding", ['is_active' => false])
            ->assertJsonPath('data.modes.0.is_active', false)
            ->assertJsonPath('data.modes.0.details.reproductive_status', 'intact')
            ->assertJsonPath('data.modes.1.is_active', true);

        $this->putJson("{$url}/playdate", ['details' => ['reproductive_status' => 'intact']])->assertUnprocessable();
        $this->putJson("{$url}/other", [])->assertNotFound();
        $this->deleteJson("{$url}/breeding")->assertJsonCount(1, 'data.modes');
    }

    public function test_health_records_need_consent_and_stay_unverified(): void
    {
        $this->owner();
        $url = self::API.'/pets/'.$this->newPet().'/health-records';
        $body = ['record_type' => 'vaccination', 'name' => 'Rabies', 'source' => 'professionally_verified', 'verification_status' => 'verified'];

        $this->postJson($url, $body)->assertForbidden()->assertJsonPath('error.code', 'health_consent_required');
        $this->postJson(self::API.'/consents', ['consents' => [['type' => 'health_records', 'version' => 'draft-1']]])
            ->assertJsonPath('data.health_records_consent.granted', true);

        $record = $this->postJson($url, $body)->assertCreated()
            ->assertJsonPath('data.health_records.0.source', 'owner_provided')
            ->assertJsonPath('data.health_records.0.verification_status', 'not_submitted')
            ->json('data.health_records.0.id');

        $this->deleteJson(self::API.'/consents/health_records')->assertOk();
        $this->deleteJson("{$url}/{$record}")->assertJsonCount(0, 'data.health_records');
    }

    public function test_other_owners_and_suspended_pets_are_locked_out(): void
    {
        $owner = $this->owner();
        $id = $this->newPet();
        $photo = $this->post(self::API."/pets/{$id}/photos", ['photo' => $this->photo()])->json('data.photos.0.url');

        $this->owner();
        $this->getJson(self::API.'/pets')->assertJsonCount(0, 'data');
        $this->getJson(self::API."/pets/{$id}")->assertNotFound();
        $this->patchJson(self::API."/pets/{$id}", ['name' => 'Mine'])->assertNotFound();
        $this->deleteJson(self::API."/pets/{$id}")->assertNotFound();
        $this->getJson(self::API.$photo)->assertNotFound();
        $this->putJson(self::API."/pets/{$id}/modes/playdate")->assertNotFound();

        Pet::find($id)->forceFill(['profile_status' => 'suspended'])->save();
        Sanctum::actingAs($owner);
        $this->patchJson(self::API."/pets/{$id}", ['profile_status' => 'active'])->assertForbidden();
    }
}

<?php

namespace Database\Seeders;

use App\Models\Pet;
use App\Models\User;
use App\Services\DiscoveryService;
use App\Services\MatchingService;
use App\Services\PhotoStorage;
use App\Support\PetOptions;
use Illuminate\Database\Seeder;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;

/** Local-only sample owners and pets around Baguio. Safe to rerun. */
class DemoSeeder extends Seeder
{
    private const PASSWORD = 'pawmate123';

    // owner, name, species, breed, sex, age (months), size, activity, traits, lat, lng
    private const PETS = [
        ['Demo Owner', 'Kiko', 'dog', 'Aspin', 'male', 36, 'medium', 'moderate', ['friendly', 'playful'], 16.402, 120.596],
        ['Demo Owner', 'Muning', 'cat', 'Puspin', 'female', 30, 'small', 'low', ['calm', 'affectionate'], 16.402, 120.596],
        ['Ana', 'Bantay', 'dog', 'Aspin', 'male', 40, 'medium', 'high', ['friendly', 'energetic'], 16.412, 120.599],
        ['Ben', 'Choco', 'dog', 'Labrador Retriever', 'male', 48, 'large', 'high', ['playful', 'friendly'], 16.420, 120.610],
        ['Carla', 'Mochi', 'dog', 'Shih Tzu', 'female', 28, 'small', 'low', ['calm', 'gentle'], 16.395, 120.585],
        ['Dado', 'Brownie', 'dog', 'Aspin', 'female', 34, 'medium', 'moderate', ['curious', 'friendly'], 16.455, 120.588],
        ['Ella', 'Max', 'dog', 'Golden Retriever', 'male', 52, 'large', 'moderate', ['gentle', 'affectionate'], 16.380, 120.620],
        ['Fred', 'Pogi', 'dog', 'Japanese Spitz', 'male', 26, 'small', 'moderate', ['playful', 'curious'], 16.430, 120.570],
        ['Gina', 'Luna', 'dog', 'Beagle', 'female', 60, 'medium', 'high', ['curious', 'energetic'], 16.360, 120.600],
        ['Hugo', 'Tagpi', 'dog', 'Aspin', 'unknown', 44, 'medium', 'low', ['shy', 'calm'], 16.405, 120.640],
        ['Ivy', 'Mingming', 'cat', 'Puspin', 'male', 32, 'medium', 'moderate', ['friendly', 'curious'], 16.410, 120.590],
        ['Jun', 'Snow', 'cat', 'Persian', 'female', 38, 'small', 'low', ['calm', 'gentle'], 16.400, 120.605],
        ['Kim', 'Tisoy', 'cat', 'Puspin', 'male', 50, 'medium', 'high', ['playful', 'independent'], 16.450, 120.590],
        ['Lea', 'Nala', 'cat', 'Siamese', 'female', 24, 'small', 'moderate', ['affectionate', 'curious'], 16.385, 120.580],
    ];

    public function run(PhotoStorage $photos, DiscoveryService $discovery, MatchingService $matching): void
    {
        if (! app()->environment('local', 'testing')) {
            $this->command?->warn('DemoSeeder only runs locally.');

            return;
        }
        $this->call(DatabaseSeeder::class);

        foreach (self::PETS as $i => [$owner, $name, $species, $breed, $sex, $age, $size, $activity, $traits, $lat, $lng]) {
            $user = $this->owner($owner, $i % 3 !== 2);
            if ($user->pets()->where('name', $name)->exists()) {
                continue;
            }

            $speciesId = DB::table('species')->where('slug', $species)->value('id');
            $pet = $user->pets()->create([
                'name' => $name, 'species_id' => $speciesId,
                'breed_id' => DB::table('breeds')->where(['species_id' => $speciesId, 'name' => $breed])->value('id'),
                'sex' => $sex, 'date_of_birth' => today()->subMonthsNoOverflow($age)->toDateString(),
                'age_confidence' => $i % 4 === 0 ? 'estimated' : 'exact',
                'size_category' => $size, 'activity_level' => $activity, 'temperament_tags' => $traits,
                'city_or_service_area' => 'Baguio',
                'bio' => "{$name} is a {$traits[0]} {$species} who enjoys time outdoors with family.",
            ]);
            $pet->setDiscoveryLocation($lat, $lng);
            $this->photo($photos, $pet, $species, $i);
            $this->modes($pet, $i);

            if ($i % 3 !== 1) {
                $pet->healthRecords()->make(['record_type' => 'vaccination', 'name' => 'Anti-rabies vaccine', 'recorded_on' => today()->subMonths(4)->toDateString()])
                    ->forceFill(['share_summary' => true])->save();
            }
            $pet->forceFill(['profile_status' => 'active'])->save();
        }

        $this->owner('Reviewer', false)->forceFill(['role' => 'reviewer'])->save();
        $this->owner('Moderator', false)->forceFill(['role' => 'moderator'])->save();
        $this->owner('Admin', false)->forceFill(['role' => 'admin'])->save();

        $this->likeRealPets($discovery, $matching);
    }

    /** About half the demo pets like each real pet, so a match can be tried from one account. */
    private function likeRealPets(DiscoveryService $discovery, MatchingService $matching): void
    {
        $emails = array_map(fn ($p) => $this->email($p[0]), self::PETS);
        $demoOwners = User::whereIn('email', $emails)->pluck('id');
        $demoPets = Pet::whereIn('owner_id', $demoOwners)->where('profile_status', 'active')->get();

        foreach (Pet::whereNotIn('owner_id', $demoOwners)->where('profile_status', 'active')->get() as $real) {
            foreach (PetOptions::MODES as $mode) {
                $eligible = $demoPets->filter(fn (Pet $demo) => $discovery->pair($demo, $real->id, $mode))->values();
                foreach ($eligible as $i => $demo) {
                    $decided = DB::table('swipes')->where(['pet_id' => $demo->id, 'target_pet_id' => $real->id, 'mode' => $mode])->exists();
                    if ($i % 2 === 0 && ! $decided) {
                        $matching->swipe($demo, $real->id, $mode, 'like');
                    }
                }
            }
        }
    }

    private function email(string $name): string
    {
        return $name === 'Demo Owner' ? 'demo@example.com' : strtolower($name).'@example.com';
    }

    private function owner(string $name, bool $approximate): User
    {
        $email = $this->email($name);
        if ($user = User::where('email', $email)->first()) {
            return $user;
        }

        $user = (new User(['email' => $email, 'password' => self::PASSWORD]))->forceFill(['email_verified_at' => now()]);
        $user->save();
        foreach (config('pawmate.policies.required') + config('pawmate.policies.optional') as $type => $version) {
            $user->consents()->create(['type' => $type, 'policy_version' => $version, 'granted_at' => now()]);
        }
        $user->ownerProfile()->create([
            'display_name' => $name, 'city_or_service_area' => 'Baguio',
            'location_precision' => $approximate ? 'approximate' : 'city',
        ]);

        return $user;
    }

    private function modes(Pet $pet, int $i): void
    {
        $social = [
            'socialization' => ['experienced', 'some', 'limited'][$i % 3],
            'comfortable_with' => [$i % 2 ? 'dogs' : 'cats', 'children'],
            'play_style' => ['gentle', 'chasing', 'side_by_side', 'wrestling'][$i % 4],
            'availability' => $i % 2 ? ['weekends', 'weekday_evenings'] : ['weekends', 'weekday_mornings'],
        ];
        $breeding = ['reproductive_status' => 'intact', 'pedigree_source' => ['none', 'owner_records', 'registry'][$i % 3]];

        foreach (['breeding' => $breeding, 'playdate' => $social, 'companion' => $social] as $mode => $details) {
            $pet->modes()->create(['mode' => $mode, 'is_active' => true, 'share_details' => true, 'details' => $details]);
        }
    }

    private function photo(PhotoStorage $photos, Pet $pet, string $species, int $i): void
    {
        $palette = [[231, 242, 237], [255, 240, 233], [230, 238, 245], [248, 238, 221]];
        $fur = [[176, 124, 82], [222, 178, 110], [120, 110, 105], [90, 70, 60], [235, 225, 210]];
        $img = imagecreatetruecolor(800, 600);
        $color = fn (array $c) => imagecolorallocate($img, ...$c);
        imagefill($img, 0, 0, $color($palette[$i % 4]));
        $coat = $color($fur[$i % 5]);
        $dark = $color([45, 40, 38]);

        foreach ([-1, 1] as $side) {
            $x = 400 + $side * 120;
            $species === 'cat'
                ? imagefilledpolygon($img, [$x - 60, 260, $x + $side * 20, 110, $x + 60, 260], $coat)
                : imagefilledellipse($img, $x + $side * 30, 300, 110, 230, $dark);
        }
        imagefilledellipse($img, 400, 320, 320, 290, $coat);
        imagefilledellipse($img, 340, 300, 30, 34, $dark);
        imagefilledellipse($img, 460, 300, 30, 34, $dark);
        imagefilledellipse($img, 400, 370, 130, 95, $color([250, 245, 238]));
        imagefilledellipse($img, 400, 350, 50, 34, $dark);

        $file = tempnam(sys_get_temp_dir(), 'pet');
        imagejpeg($img, $file, 85);
        $upload = new UploadedFile($file, 'pet.jpg', 'image/jpeg', null, true);
        $pet->photos()->make([
            'path' => $photos->store($upload, "pets/{$pet->id}"),
            'thumbnail_path' => $photos->store($upload, "pets/{$pet->id}", 400),
        ])->forceFill(['moderation_status' => 'approved'])->save();
        unlink($file);
    }
}

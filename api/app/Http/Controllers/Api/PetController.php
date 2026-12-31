<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetResource;
use App\Models\Pet;
use App\Models\PetPhoto;
use App\Models\Species;
use App\Models\User;
use App\Services\PhotoStorage;
use App\Services\VerificationService;
use App\Support\ApiException;
use App\Support\PetOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class PetController extends Controller
{
    public function options(): JsonResponse
    {
        return response()->json(['data' => [
            'species' => Species::where('is_supported', true)->with('breeds')->orderBy('name')->get()
                ->map(fn (Species $s) => [
                    'id' => $s->id,
                    'name' => $s->name,
                    'breeds' => $s->breeds->map->only(['id', 'name'])->values(),
                ]),
            'options' => PetOptions::COMMON,
            'modes' => PetOptions::MODES,
            'details' => PetOptions::DETAILS,
            'filters' => collect(PetOptions::MODES)->mapWithKeys(fn ($m) => [$m => (object) PetOptions::filterChoices($m)]),
            'max_photos' => config('pawmate.pets.max_photos'),
        ]]);
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        // Bounded by pets.max_per_owner.
        return PetResource::collection($request->user()->pets()->with(PetResource::WITH)->oldest()->get());
    }

    public function store(Request $request): JsonResponse
    {
        $user = $request->user();
        if (! $user->ownerProfile) {
            throw new ApiException(409, 'profile_required', 'Set up your profile first.');
        }
        $data = $this->validated($request, new Pet);
        $data['city_or_service_area'] ??= $user->ownerProfile->city_or_service_area;

        $pet = DB::transaction(function () use ($user, $data) {
            User::whereKey($user->id)->lockForUpdate()->first();
            $max = config('pawmate.pets.max_per_owner');
            if ($user->pets()->count() >= $max) {
                throw new ApiException(422, 'pet_limit', "You can add up to {$max} pets.");
            }

            return $user->pets()->create($data);
        });

        return $this->resource($pet)->response()->setStatusCode(201);
    }

    public function show(Request $request, string $pet): PetResource
    {
        return $this->resource(self::owned($request, $pet));
    }

    public function update(Request $request, string $pet): PetResource
    {
        $pet = self::editable($request, $pet);
        $data = $this->validated($request, $pet);
        $status = $data['profile_status'] ?? null;
        unset($data['profile_status']);

        DB::transaction(function () use ($pet, $data, $status) {
            $pet->fill($data)->save();
            $pet->load(['photos', 'modes']);

            if ($status === 'active' && $pet->missingFields() !== []) {
                throw new ApiException(422, 'profile_incomplete', 'Finish the required details before activating this profile.');
            }
            if ($status) {
                $pet->forceFill(['profile_status' => $status])->save();
            }
            $pet->enforceCompleteness();
        });

        return $this->resource($pet);
    }

    public function destroy(Request $request, string $pet, PhotoStorage $photos, VerificationService $verifications): Response
    {
        $pet = self::owned($request, $pet);
        $paths = $pet->photos->flatMap(fn (PetPhoto $p) => [$p->path, $p->thumbnail_path])->all();
        $documents = $verifications->paths($pet->healthRecords()->getQuery());
        $pet->delete();
        $photos->delete(...$paths);
        $verifications->deleteFiles($documents);

        return response()->noContent();
    }

    public static function owned(Request $request, string $id): Pet
    {
        return $request->user()->pets()->findOrFail($id);
    }

    public static function editable(Request $request, string $id): Pet
    {
        $pet = self::owned($request, $id);
        if ($pet->profile_status === 'suspended') {
            throw new ApiException(403, 'pet_suspended', 'This pet profile is suspended and can’t be edited.');
        }

        return $pet;
    }

    public static function resource(Pet $pet): PetResource
    {
        return new PetResource($pet->load(PetResource::WITH));
    }

    private function validated(Request $request, Pet $pet): array
    {
        $in = fn (string $key) => ['nullable', Rule::in(PetOptions::COMMON[$key])];
        $speciesId = $request->has('species_id') ? $request->input('species_id') : $pet->species_id;

        $data = $request->validate([
            'name' => [$pet->exists ? 'sometimes' : 'required', 'required', 'string', 'max:80'],
            'species_id' => ['nullable', 'integer', Rule::exists('species', 'id')->where('is_supported', true)],
            'breed_id' => ['nullable', 'integer', Rule::exists('breeds', 'id')->where('species_id', is_numeric($speciesId) ? (int) $speciesId : 0)],
            'breed_name' => ['nullable', 'string', 'max:120'],
            'sex' => $in('sex'),
            'date_of_birth' => ['nullable', 'date_format:Y-m-d', 'before_or_equal:today', 'after:1980-01-01'],
            'age_confidence' => $in('age_confidence'),
            'size_category' => $in('size_category'),
            'city_or_service_area' => ['nullable', 'string', 'max:120'],
            'temperament_tags' => ['sometimes', 'array', 'max:5'],
            'temperament_tags.*' => ['string', 'distinct', Rule::in(PetOptions::COMMON['temperament_tags'])],
            'activity_level' => $in('activity_level'),
            'bio' => ['nullable', 'string', 'max:500'],
            'profile_status' => $pet->exists ? ['sometimes', Rule::in(['active', 'paused'])] : ['prohibited'],
        ]);

        if (array_key_exists('species_id', $data) && (int) $data['species_id'] !== (int) $pet->species_id) {
            $data += ['breed_id' => null, 'breed_name' => null];
        }
        if (! empty($data['breed_id'])) {
            $data['breed_name'] = null;
        } elseif (! empty($data['breed_name'])) {
            $data['breed_id'] = null;
        }

        if (array_key_exists('date_of_birth', $data) || array_key_exists('age_confidence', $data)) {
            $confidence = array_key_exists('age_confidence', $data) ? $data['age_confidence'] : $pet->age_confidence;
            $dob = array_key_exists('date_of_birth', $data) ? $data['date_of_birth'] : $pet->date_of_birth;
            if ($confidence === 'unknown') {
                $data['date_of_birth'] = null;
            } elseif ($dob && ! $confidence) {
                $data['age_confidence'] = 'exact';
            } elseif (! $dob && $confidence) {
                throw ValidationException::withMessages(['date_of_birth' => 'Enter a date of birth or estimated age.']);
            }
        }

        if (isset($data['temperament_tags'])) {
            $data['temperament_tags'] = array_values($data['temperament_tags']);
        }

        return $data;
    }
}

<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CandidateResource;
use App\Models\PetPreference;
use App\Services\DiscoveryService;
use App\Services\PhotoStorage;
use App\Support\ApiException;
use App\Support\PetOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\StreamedResponse;

class DiscoveryController extends Controller
{
    public function __construct(private readonly DiscoveryService $discovery) {}

    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'pet_id' => ['required', 'uuid'],
            'mode' => ['required', Rule::in(PetOptions::MODES)],
            'page' => ['sometimes', 'integer', 'between:1,1000'],
        ]);

        $pet = PetController::owned($request, $data['pet_id']);
        $mode = $pet->modes()->where(['mode' => $data['mode'], 'is_active' => true])->first();
        if ($pet->profile_status !== 'active' || ! $mode) {
            throw new ApiException(409, 'pet_not_discoverable', 'Activate this pet and turn on this mode to start discovering.');
        }

        $prefs = $mode->preference ?? new PetPreference;
        $all = $this->discovery->candidates($pet, $data['mode'], $prefs);

        $perPage = config('pawmate.discovery.per_page');
        $page = (int) ($data['page'] ?? 1);
        $items = $all->forPage($page, $perPage)
            ->map(fn (array $c) => CandidateResource::make($c['pet'], $c['km'], $c['compatibility']))->values();

        return response()->json((new LengthAwarePaginator($items, $all->count(), $perPage, $page))->toArray() + [
            'preferences' => $prefs->toApi(),
            'default_distance_km' => config('pawmate.discovery.default_distance_km'),
        ]);
    }

    public function putPreferences(Request $request, string $pet, string $mode): JsonResponse
    {
        $pet = PetController::editable($request, $pet);
        $record = $pet->modes()->where('mode', $mode)->firstOrFail();

        $choices = PetOptions::filterChoices($mode);
        $rules = [
            'max_distance_km' => ['nullable', 'integer', 'between:1,200'],
            'min_age_months' => ['nullable', 'integer', 'between:0,600'],
            'max_age_months' => ['nullable', 'integer', 'between:0,600'],
            'filters' => ['sometimes', 'array:'.implode(',', ['breed_ids', ...array_keys($choices)])],
            'filters.breed_ids' => ['array', 'max:30'],
            'filters.breed_ids.*' => ['integer', 'distinct', Rule::exists('breeds', 'id')->where('species_id', $pet->species_id ?? 0)],
        ];
        foreach ($choices as $key => $allowed) {
            $rules["filters.{$key}"] = ['array', 'max:'.count($allowed)];
            $rules["filters.{$key}.*"] = ['string', 'distinct', Rule::in($allowed)];
        }
        $data = $request->validate($rules);

        $min = $data['min_age_months'] ?? null;
        $max = $data['max_age_months'] ?? null;
        if ($min !== null && $max !== null && $min > $max) {
            throw ValidationException::withMessages(['max_age_months' => 'The maximum age must be at least the minimum age.']);
        }

        $filters = array_map('array_values', array_filter($data['filters'] ?? []));
        if (isset($filters['breed_ids'])) {
            $filters['breed_ids'] = array_map('intval', $filters['breed_ids']);
        }

        $prefs = $record->preference()->updateOrCreate([], [
            'max_distance_km' => isset($data['max_distance_km']) ? (int) $data['max_distance_km'] : null,
            'min_age_months' => $min === null ? null : (int) $min,
            'max_age_months' => $max === null ? null : (int) $max,
            'filters' => $filters,
        ]);

        return response()->json(['data' => $prefs->toApi()]);
    }

    public function photo(Request $request, string $pet, string $photo, PhotoStorage $photos): StreamedResponse
    {
        $pet = $this->discovery->visibleTo($request->user()->id)
            ->whereHas('modes', fn ($q) => $q->where('is_active', true))
            ->findOrFail($pet);
        $photo = $pet->photos()->where('moderation_status', 'approved')->findOrFail($photo);

        return $photos->response($request->query('size') === 'thumb' ? ($photo->thumbnail_path ?? $photo->path) : $photo->path);
    }
}

<?php

namespace App\Services;

use App\Models\Pet;
use App\Models\PetPreference;
use App\Support\PetOptions;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Arr;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class DiscoveryService
{
    // City-only owners are matched on a coarser 0.1° grid (about 11 km).
    private const POINT = "(CASE WHEN owner_profiles.location_precision = 'approximate' THEN pets.discovery_location
        ELSE ST_SnapToGrid(pets.discovery_location::geometry, 0.1)::geography END)";

    public function __construct(private readonly Compatibility $compatibility) {}

    /** Pets that may be shown to this viewer at all. */
    public function visibleTo(string $viewerId): Builder
    {
        return Pet::query()
            ->select('pets.*')
            ->join('users', 'users.id', '=', 'pets.owner_id')
            ->join('owner_profiles', 'owner_profiles.user_id', '=', 'pets.owner_id')
            ->where('pets.profile_status', 'active')
            ->where('users.status', 'active')
            ->where('pets.owner_id', '!=', $viewerId)
            ->whereNotExists(fn ($q) => $q->from('blocks')->where(fn ($q) => $q
                ->where(fn ($q) => $q->where('blocker_id', $viewerId)->whereColumn('blocked_id', 'pets.owner_id'))
                ->orWhere(fn ($q) => $q->where('blocked_id', $viewerId)->whereColumn('blocker_id', 'pets.owner_id'))));
    }

    /** @return Collection<int, array{pet: Pet, km: ?float, rank: float, compatibility: array}> */
    public function candidates(Pet $own, string $mode, PetPreference $prefs): Collection
    {
        $activeMode = fn ($q) => $q->where('mode', $mode)->where('is_active', true);
        $own->load(['modes' => $activeMode]);

        $query = $this->visibleTo($own->owner_id)
            ->where('pets.species_id', $own->species_id)
            ->whereHas('species', fn ($q) => $q->where('is_supported', true))
            ->whereHas('modes', $activeMode)
            ->with([
                'species', 'breed', 'owner.ownerProfile',
                'modes' => $activeMode,
                'photos' => fn ($q) => $q->where('moderation_status', 'approved'),
                'healthRecords' => fn ($q) => $q->where('share_summary', true)->whereExists(fn ($q) => $q
                    ->from('consents')->join('pets as p', 'p.owner_id', '=', 'consents.user_id')
                    ->whereColumn('p.id', 'health_records.pet_id')
                    ->whereNull('consents.withdrawn_at')
                    ->where(['consents.type' => 'health_records', 'consents.policy_version' => config('pawmate.policies.optional.health_records')])),
            ]);

        $this->withinArea($query, $own, $prefs->radiusKm());
        $this->applyFilters($query, $prefs);
        if ($mode === 'breeding' && $own->sex !== 'unknown') {
            $query->where('pets.sex', '!=', $own->sex);
        }

        $rules = $mode === 'breeding' ? Compatibility::rulesFor($own->species_id) : collect();
        $detailFilters = Arr::except($prefs->filters, ['breed_ids', ...array_keys(PetOptions::COMMON)]);

        // ponytail: ranks the nearest N candidates in PHP; move scoring into SQL if a market outgrows the cap.
        return $query->orderByDesc('pets.updated_at')->orderBy('pets.id')
            ->limit(config('pawmate.discovery.max_candidates'))->get()
            ->filter(fn (Pet $pet) => $this->matchesDetails($pet, $detailFilters))
            ->map(function (Pet $pet) use ($own, $mode, $prefs, $rules) {
                $km = $pet->distance_m === null ? null : $pet->distance_m / 1000;
                $result = $this->compatibility->evaluate($mode, $own, $pet, $prefs, $rules, $km);

                return $result ? ['pet' => $pet, 'km' => $km] + $result : null;
            })
            ->filter()
            ->sortByDesc('rank')
            ->values();
    }

    private function withinArea(Builder $query, Pet $own, int $km): void
    {
        $sameCity = fn ($q) => $q->whereRaw('lower(trim(pets.city_or_service_area)) = lower(trim(?))', [$own->city_or_service_area]);

        if ($own->discovery_location === null) {
            $sameCity($query);

            return;
        }

        $origin = DB::table('pets')->where('id', $own->id)->selectRaw('ST_AsText(discovery_location) as wkt')->value('wkt');
        $point = self::POINT;
        $query->selectRaw("ST_Distance({$point}, ST_GeogFromText(?)) as distance_m", [$origin])
            ->where(fn ($q) => $q
                ->whereRaw("ST_DWithin({$point}, ST_GeogFromText(?), ?)", [$origin, $km * 1000])
                ->orWhere(fn ($q) => $sameCity($q->whereNull('pets.discovery_location'))))
            ->orderByRaw('distance_m asc nulls last');
    }

    private function applyFilters(Builder $query, PetPreference $prefs): void
    {
        if ($prefs->min_age_months !== null) {
            $query->where('pets.date_of_birth', '<=', today()->subMonthsNoOverflow($prefs->min_age_months)->toDateString());
        }
        if ($prefs->max_age_months !== null) {
            $query->where('pets.date_of_birth', '>', today()->subMonthsNoOverflow($prefs->max_age_months + 1)->toDateString());
        }
        $f = $prefs->filters;
        if (! empty($f['breed_ids'])) {
            $query->whereIn('pets.breed_id', $f['breed_ids']);
        }
        foreach (['size_category', 'activity_level'] as $column) {
            if (! empty($f[$column])) {
                $query->whereIn("pets.{$column}", $f[$column]);
            }
        }
        if (! empty($f['temperament_tags'])) {
            $query->where(function ($q) use ($f) {
                foreach ($f['temperament_tags'] as $tag) {
                    $q->orWhereJsonContains('pets.temperament_tags', $tag);
                }
            });
        }
    }

    private function matchesDetails(Pet $pet, array $filters): bool
    {
        $shared = Compatibility::sharedDetails($pet->modes->first());
        foreach ($filters as $key => $wanted) {
            if ($wanted && ! array_intersect($wanted, Arr::wrap($shared[$key] ?? []))) {
                return false;
            }
        }

        return true;
    }
}

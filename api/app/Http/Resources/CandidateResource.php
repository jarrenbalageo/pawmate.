<?php

namespace App\Http\Resources;

use App\Models\HealthRecord;
use App\Models\Pet;
use App\Models\PetPhoto;
use App\Services\Compatibility;

/** Public view of another owner's pet. Add fields deliberately. */
class CandidateResource
{
    public static function make(Pet $pet, ?float $km, array $compatibility): array
    {
        $owner = $pet->owner->ownerProfile;
        $url = fn (PetPhoto $p) => "/discovery/pets/{$pet->id}/photos/{$p->id}";

        return [
            'id' => $pet->id,
            'name' => $pet->name,
            'species_name' => $pet->species->name,
            'breed_name' => $pet->breed?->name ?? $pet->breed_name,
            'sex' => $pet->sex,
            'age_months' => $pet->ageInMonths(),
            'age_confidence' => $pet->age_confidence,
            'size_category' => $pet->size_category,
            'city_or_service_area' => $pet->city_or_service_area,
            'distance_km' => $km !== null && $owner->location_precision === 'approximate' ? self::roundKm($km) : null,
            'temperament_tags' => $pet->temperament_tags,
            'activity_level' => $pet->activity_level,
            'bio' => $pet->bio,
            'photos' => $pet->photos->map(fn (PetPhoto $p) => [
                'id' => $p->id,
                'url' => $url($p),
                'thumbnail_url' => $url($p).'?size=thumb',
            ])->values(),
            'details' => (object) Compatibility::sharedDetails($pet->modes->first()),
            'health_records' => $pet->healthRecords->map(fn (HealthRecord $r) => [
                'id' => $r->id,
                'record_type' => $r->record_type,
                'name' => $r->name,
                'recorded_on' => $r->recorded_on?->toDateString(),
                'source' => $r->source,
                'verification_status' => $r->verification_status,
            ])->values(),
            'owner' => [
                'display_name' => $owner->display_name,
                'identity_verified' => $owner->identity_status === 'verified',
            ],
            'compatibility' => $compatibility,
        ];
    }

    private static function roundKm(float $km): int
    {
        return $km < 10 ? max(1, (int) round($km)) : (int) (round($km / 5) * 5);
    }
}

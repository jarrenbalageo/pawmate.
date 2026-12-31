<?php

namespace App\Http\Resources;

use App\Models\HealthRecord;
use App\Models\HealthRecordDocument;
use App\Models\Pet;
use App\Models\PetMode;
use App\Models\PetPhoto;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** Owner-only view. Discovery needs its own, narrower resource. */
class PetResource extends JsonResource
{
    public const WITH = ['species', 'breed', 'photos', 'modes', 'healthRecords.documents', 'healthRecords.verifications'];

    public function toArray(Request $request): array
    {
        $missing = $this->missingFields();
        $total = count(Pet::REQUIRED);

        return [
            'id' => $this->id,
            'name' => $this->name,
            'species_id' => $this->species_id,
            'species_name' => $this->species?->name,
            'breed_id' => $this->breed_id,
            'breed_name' => $this->breed?->name ?? $this->breed_name,
            'sex' => $this->sex,
            'date_of_birth' => $this->date_of_birth?->toDateString(),
            'age_confidence' => $this->age_confidence,
            'size_category' => $this->size_category,
            'city_or_service_area' => $this->city_or_service_area,
            'temperament_tags' => $this->temperament_tags,
            'activity_level' => $this->activity_level,
            'bio' => $this->bio,
            'has_location' => $this->discovery_location !== null,
            'profile_status' => $this->profile_status,
            'completeness' => (int) round(100 * ($total - count($missing)) / $total),
            'missing_fields' => $missing,
            'photos' => $this->photos->map(fn (PetPhoto $p) => [
                'id' => $p->id,
                'url' => "/pets/{$this->id}/photos/{$p->id}",
                'thumbnail_url' => "/pets/{$this->id}/photos/{$p->id}?size=thumb",
                'moderation_status' => $p->moderation_status,
            ])->values(),
            'modes' => $this->modes->map(fn (PetMode $m) => [
                'mode' => $m->mode,
                'is_active' => $m->is_active,
                'share_details' => $m->share_details,
                'details' => (object) $m->details,
            ])->values(),
            'health_records' => $this->healthRecords->map(fn (HealthRecord $r) => [
                'id' => $r->id,
                'record_type' => $r->record_type,
                'name' => $r->name,
                'recorded_on' => $r->recorded_on?->toDateString(),
                'issuer' => $r->issuer,
                'notes' => $r->notes,
                'source' => $r->effectiveSource(),
                'verification_status' => $r->status(),
                'share_summary' => $r->share_summary,
                'documents' => $r->documents->map(fn (HealthRecordDocument $d) => [
                    'id' => $d->id,
                    'url' => "/health-records/{$r->id}/documents/{$d->id}",
                ])->values(),
                'review' => ($v = $r->verification_status === 'not_submitted' ? null : $r->verifications->first()) ? [
                    'scope' => $v->scope,
                    'reason' => $v->decision_reason,
                    'decided_at' => $v->decided_at?->toIso8601String(),
                    'expires_at' => $v->expires_at?->toIso8601String(),
                ] : null,
            ])->values(),
        ];
    }
}

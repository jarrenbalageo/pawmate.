<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;

#[Fillable(['name', 'species_id', 'breed_id', 'breed_name', 'sex', 'date_of_birth', 'age_confidence', 'size_category', 'city_or_service_area', 'temperament_tags', 'activity_level', 'bio'])]
#[Hidden(['discovery_location'])]
class Pet extends Model
{
    use HasUuids;

    /** Minimum fields before a pet can enter discovery. */
    public const REQUIRED = ['photos', 'species', 'breed', 'sex', 'age', 'size_category', 'city_or_service_area', 'temperament_tags', 'activity_level', 'bio', 'modes'];

    protected $attributes = ['profile_status' => 'draft', 'temperament_tags' => '[]'];

    protected function casts(): array
    {
        return ['date_of_birth' => 'immutable_date', 'temperament_tags' => 'array'];
    }

    public function owner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'owner_id');
    }

    /** Snaps to a 0.01° grid (about 1 km) so exact coordinates are never stored. */
    public function setDiscoveryLocation(float $lat, float $lng): void
    {
        DB::update('UPDATE pets SET discovery_location = ST_SetSRID(ST_MakePoint(?, ?), 4326)::geography WHERE id = ?', [round($lng, 2), round($lat, 2), $this->id]);
        $this->refresh();
    }

    public function ageInMonths(): ?int
    {
        return $this->date_of_birth ? (int) $this->date_of_birth->diffInMonths(today()) : null;
    }

    public function species(): BelongsTo
    {
        return $this->belongsTo(Species::class);
    }

    public function breed(): BelongsTo
    {
        return $this->belongsTo(Breed::class);
    }

    public function photos(): HasMany
    {
        return $this->hasMany(PetPhoto::class)->orderBy('position');
    }

    public function modes(): HasMany
    {
        return $this->hasMany(PetMode::class)->orderBy('mode');
    }

    public function healthRecords(): HasMany
    {
        return $this->hasMany(HealthRecord::class)->latest();
    }

    /** @return list<string> */
    public function missingFields(): array
    {
        $present = [
            'photos' => $this->photos->where('moderation_status', '!=', 'rejected')->isNotEmpty(),
            'species' => $this->species_id !== null,
            'breed' => $this->breed_id !== null || filled($this->breed_name),
            'sex' => $this->sex !== null,
            'age' => $this->date_of_birth !== null || $this->age_confidence === 'unknown',
            'size_category' => $this->size_category !== null,
            'city_or_service_area' => filled($this->city_or_service_area),
            'temperament_tags' => ! empty($this->temperament_tags),
            'activity_level' => $this->activity_level !== null,
            'bio' => filled($this->bio),
            'modes' => $this->modes->isNotEmpty(),
        ];

        return array_keys(array_filter($present, fn (bool $ok) => ! $ok));
    }

    /** An active pet that loses a required field drops back to draft. */
    public function enforceCompleteness(): void
    {
        $this->load(['photos', 'modes']);
        if ($this->profile_status === 'active' && $this->missingFields() !== []) {
            $this->forceFill(['profile_status' => 'draft'])->save();
        }
    }
}

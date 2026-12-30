<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['max_distance_km', 'min_age_months', 'max_age_months', 'filters'])]
class PetPreference extends Model
{
    use HasUuids;

    protected $attributes = ['filters' => '{}'];

    protected function casts(): array
    {
        return ['filters' => 'array'];
    }

    public function radiusKm(): int
    {
        return $this->max_distance_km ?? config('pawmate.discovery.default_distance_km');
    }

    public function toApi(): array
    {
        return [
            'max_distance_km' => $this->max_distance_km,
            'min_age_months' => $this->min_age_months,
            'max_age_months' => $this->max_age_months,
            'filters' => (object) $this->filters,
        ];
    }
}

<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasOne;

#[Fillable(['mode', 'is_active', 'details', 'share_details'])]
class PetMode extends Model
{
    use HasUuids;

    protected $attributes = ['is_active' => false, 'details' => '{}', 'share_details' => false];

    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'details' => 'array', 'share_details' => 'boolean'];
    }

    public function preference(): HasOne
    {
        return $this->hasOne(PetPreference::class);
    }
}

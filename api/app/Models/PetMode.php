<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['mode', 'is_active', 'details'])]
class PetMode extends Model
{
    use HasUuids;

    protected $attributes = ['is_active' => false, 'details' => '{}'];

    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'details' => 'array'];
    }
}

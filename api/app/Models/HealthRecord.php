<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

// Source and verification status are deliberately not fillable.
#[Fillable(['record_type', 'name', 'recorded_on', 'issuer', 'notes'])]
class HealthRecord extends Model
{
    use HasUuids;

    protected $attributes = ['source' => 'owner_provided', 'verification_status' => 'not_submitted', 'share_summary' => false];

    protected function casts(): array
    {
        return ['recorded_on' => 'immutable_date', 'share_summary' => 'boolean'];
    }
}

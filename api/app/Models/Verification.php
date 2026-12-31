<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Table;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Table('veterinary_verifications')]
class Verification extends Model
{
    use HasUuids;

    public const OPEN = ['submitted', 'under_review'];

    protected $guarded = [];

    protected function casts(): array
    {
        return ['evidence_reviewed' => 'array', 'decided_at' => 'datetime', 'expires_at' => 'datetime'];
    }

    public function pet(): BelongsTo
    {
        return $this->belongsTo(Pet::class);
    }

    public function record(): BelongsTo
    {
        return $this->belongsTo(HealthRecord::class, 'health_record_id');
    }
}

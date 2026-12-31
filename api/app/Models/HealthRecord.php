<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

// Source and verification status are deliberately not fillable.
#[Fillable(['record_type', 'name', 'recorded_on', 'issuer', 'notes'])]
class HealthRecord extends Model
{
    use HasUuids;

    protected $attributes = ['source' => 'owner_provided', 'verification_status' => 'not_submitted', 'share_summary' => false];

    protected function casts(): array
    {
        return ['recorded_on' => 'immutable_date', 'share_summary' => 'boolean', 'verification_expires_at' => 'datetime'];
    }

    public function documents(): HasMany
    {
        return $this->hasMany(HealthRecordDocument::class)->oldest()->orderBy('id');
    }

    public function verifications(): HasMany
    {
        return $this->hasMany(Verification::class)->latest()->orderByDesc('id');
    }

    public function status(): string
    {
        return $this->verification_status === 'verified' && $this->verification_expires_at?->isPast()
            ? 'expired'
            : $this->verification_status;
    }

    public function effectiveSource(): string
    {
        return $this->status() === 'expired' ? 'document_uploaded' : $this->source;
    }

    /** A rejected or revoked document doesn't support the record. */
    public function publicSource(): string
    {
        return in_array($this->status(), ['rejected', 'revoked'], true) ? 'owner_provided' : $this->effectiveSource();
    }
}

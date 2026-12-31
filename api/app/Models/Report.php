<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

class Report extends Model
{
    use HasUuids;

    public const OPEN = ['open', 'in_review', 'escalated'];

    public const REASONS = ['animal_abuse', 'harassment', 'scam', 'fake_profile', 'inappropriate', 'spam', 'other'];

    public const URGENT = ['animal_abuse'];

    protected $guarded = [];

    protected $attributes = ['priority' => 'normal', 'status' => 'open'];

    protected function casts(): array
    {
        return ['evidence' => 'array', 'resolved_at' => 'datetime'];
    }
}

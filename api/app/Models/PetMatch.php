<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

// Named PetMatch because `match` is reserved in PHP.
#[Table('matches')]
class PetMatch extends Model
{
    use HasUuids;

    protected $guarded = [];

    protected function casts(): array
    {
        return ['ended_at' => 'datetime'];
    }

    /** The schema requires the pair in ascending id order. */
    public static function pairKey(string $a, string $b, string $mode): array
    {
        [$a, $b] = strcmp($a, $b) < 0 ? [$a, $b] : [$b, $a];

        return ['pet_a_id' => $a, 'pet_b_id' => $b, 'mode' => $mode];
    }

    public function petA(): BelongsTo
    {
        return $this->belongsTo(Pet::class, 'pet_a_id');
    }

    public function petB(): BelongsTo
    {
        return $this->belongsTo(Pet::class, 'pet_b_id');
    }

    public function scopeInvolving(Builder $query, string $userId): void
    {
        $mine = fn () => Pet::where('owner_id', $userId)->select('id');
        $query->where(fn ($q) => $q->whereIn('pet_a_id', $mine())->orWhereIn('pet_b_id', $mine()));
    }

    /** @return array{Pet, Pet} The viewer's pet, then the other one. */
    public function sides(string $userId): array
    {
        return $this->petA->owner_id === $userId ? [$this->petA, $this->petB] : [$this->petB, $this->petA];
    }
}

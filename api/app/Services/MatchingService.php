<?php

namespace App\Services;

use App\Http\Resources\CandidateResource;
use App\Models\Pet;
use App\Models\PetMatch;
use App\Notifications\MatchActivity;
use App\Support\ApiException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class MatchingService
{
    public function __construct(private readonly DiscoveryService $discovery) {}

    /** Records a final decision and returns the resulting match, if any. */
    public function swipe(Pet $own, string $targetId, string $mode, string $action): ?PetMatch
    {
        $key = PetMatch::pairKey($own->id, $targetId, $mode);

        $match = DB::transaction(function () use ($own, $targetId, $mode, $action, $key) {
            // Serializes both directions so simultaneous likes can't miss each other.
            DB::select('SELECT pg_advisory_xact_lock(hashtextextended(?, 0))', [implode(':', $key)]);

            $swipe = ['pet_id' => $own->id, 'target_pet_id' => $targetId, 'mode' => $mode];
            $previous = DB::table('swipes')->where($swipe)->value('action');
            if ($previous !== null && $previous !== $action) {
                throw new ApiException(409, 'already_swiped', 'You already decided on this pet.');
            }
            if ($previous === null) {
                DB::table('swipes')->insert($swipe + [
                    'id' => (string) Str::uuid7(), 'user_id' => $own->owner_id, 'action' => $action,
                    'created_at' => now(), 'updated_at' => now(),
                ]);
            }

            if ($action !== 'like' || ! DB::table('swipes')->where([
                'pet_id' => $targetId, 'target_pet_id' => $own->id, 'mode' => $mode, 'action' => 'like',
            ])->exists()) {
                return null;
            }

            $match = PetMatch::firstOrCreate($key);

            return $match->ended_at ? null : $match;
        });

        // The owner who completed the match sees it in the response.
        if ($match?->wasRecentlyCreated) {
            Pet::find($targetId)->owner->notify(new MatchActivity('new_match', $match->id, $own->name));
        }

        return $match;
    }

    public function visible(string $userId): Builder
    {
        $visible = fn () => $this->discovery->visibleTo($userId)->select('pets.id');
        $mine = fn () => Pet::where('owner_id', $userId)->select('id');
        $modeOn = fn (string $column) => fn ($q) => $q->from('pet_modes')
            ->whereColumn('pet_modes.pet_id', "matches.{$column}")
            ->whereColumn('pet_modes.mode', 'matches.mode')
            ->where('pet_modes.is_active', true);

        return PetMatch::query()->whereNull('matches.ended_at')->with(['petA', 'petB'])
            ->where(fn ($q) => $q
                ->where(fn ($q) => $q->whereIn('pet_a_id', $mine())->whereIn('pet_b_id', $visible()))
                ->orWhere(fn ($q) => $q->whereIn('pet_b_id', $mine())->whereIn('pet_a_id', $visible())))
            ->whereExists($modeOn('pet_a_id'))->whereExists($modeOn('pet_b_id'));
    }

    /** @return array{0: PetMatch, 1: array} */
    public function find(string $id, string $userId): array
    {
        $match = $this->visible($userId)->findOrFail($id);
        $data = $this->resolve($match, $userId);
        abort_unless($data, 404);

        return [$match, $data];
    }

    public function resolve(PetMatch $match, string $userId): ?array
    {
        [$own, $other] = $match->sides($userId);
        $pair = $this->discovery->pair($own, $other->id, $match->mode);

        return $pair ? $this->present($match, $own, $pair) : null;
    }

    public function present(PetMatch $match, Pet $own, array $pair): array
    {
        return [
            'id' => $match->id,
            'mode' => $match->mode,
            'matched_at' => $match->created_at->toIso8601String(),
            'pet' => ['id' => $own->id, 'name' => $own->name],
            'candidate' => CandidateResource::make($pair['pet'], $pair['km'], $pair['compatibility']),
        ];
    }
}

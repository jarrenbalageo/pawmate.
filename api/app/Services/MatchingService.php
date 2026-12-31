<?php

namespace App\Services;

use App\Models\Pet;
use App\Models\PetMatch;
use App\Support\ApiException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class MatchingService
{
    /** Records a final decision and returns the resulting match, if any. */
    public function swipe(Pet $own, string $targetId, string $mode, string $action): ?PetMatch
    {
        $key = PetMatch::pairKey($own->id, $targetId, $mode);

        return DB::transaction(function () use ($own, $targetId, $mode, $action, $key) {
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
    }
}

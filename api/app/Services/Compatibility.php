<?php

namespace App\Services;

use App\Models\Pet;
use App\Models\PetMode;
use App\Models\PetPreference;
use App\Support\PetOptions;
use Illuminate\Support\Arr;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Rules-based fit between two pets. The rank orders results and is never shown.
 * Expects each pet's `modes` and `healthRecords` relations to be preloaded for this mode.
 */
class Compatibility
{
    private const DISCLAIMERS = [
        'breeding' => 'This compares profile details only. It isn’t veterinary advice or genetic clearance. Consult a veterinarian before any breeding decision.',
        'playdate' => 'This compares profile details only and can’t guarantee pets will get along. Meet somewhere public and supervise play.',
        'companion' => 'This compares profile details only and can’t guarantee pets will get along. Introduce them gradually and supervise.',
    ];

    private array $factors = [];

    private array $warnings = [];

    private float $rank = 0;

    /** Latest reviewed, active version of each rule for a species. */
    public static function rulesFor(int $speciesId): Collection
    {
        return DB::table('eligibility_rules')
            ->where('species_id', $speciesId)
            ->whereNotNull('reviewed_by')->whereNotNull('reviewed_at')->whereNull('retired_at')
            ->orderByDesc('version')->get()
            ->unique(fn ($r) => "{$r->breed_id}:{$r->key}")
            ->map(function ($r) {
                $r->parameters = json_decode($r->parameters, true) ?: [];

                return $r;
            })->values();
    }

    public static function sharedDetails(PetMode $mode): array
    {
        return $mode->share_details ? Arr::only($mode->details, PetOptions::SHAREABLE[$mode->mode]) : [];
    }

    /** @return array{rank: float, compatibility: array}|null Null when the pair is excluded. */
    public function evaluate(string $mode, Pet $own, Pet $other, PetPreference $prefs, Collection $rules, ?float $km): ?array
    {
        $this->factors = [];
        $this->warnings = [];
        $this->rank = 0;

        $mine = $own->modes->first()->details;
        $theirs = self::sharedDetails($other->modes->first());

        $status = match ($mode) {
            'breeding' => $this->breeding($own, $other, $mine, $theirs, $rules),
            'playdate' => $this->playdate($own, $other, $mine, $theirs),
            'companion' => $this->companion($own, $other, $mine, $theirs),
        };
        if ($status === null) {
            return null;
        }

        $this->common($own, $other, $prefs, $km);

        return [
            'rank' => $this->rank,
            'compatibility' => [
                'status' => $status,
                'factors' => $this->factors,
                'warnings' => array_values(array_unique($this->warnings)),
                'disclaimer' => self::DISCLAIMERS[$mode],
            ],
        ];
    }

    private function common(Pet $own, Pet $other, PetPreference $prefs, ?float $km): void
    {
        if (! empty($prefs->filters['breed_ids'])) {
            $this->factor('Breed', 'Matches your selected breeds.', true, 0);
        } elseif ($own->breed_id && $own->breed_id === $other->breed_id) {
            $this->factor('Breed', "Same breed as {$own->name}.", true, 1);
        }

        if ($km === null || $km > $prefs->radiusKm()) {
            $this->factor('Location', "In {$other->city_or_service_area}.", true, 0);
        } else {
            $this->factor('Distance', "Within {$prefs->radiusKm()} km.", true, 2 * max(0, 1 - $km / $prefs->radiusKm()));
        }
    }

    private function breeding(Pet $own, Pet $other, array $mine, array $theirs, Collection $rules): ?string
    {
        $raw = $other->modes->first()->details;
        // Hard exclusion applies even to private details; it only hides the pet.
        if (($mine['reproductive_status'] ?? null) === 'spayed_neutered' || ($raw['reproductive_status'] ?? null) === 'spayed_neutered') {
            return null;
        }
        if ($own->sex !== 'unknown' && $own->sex === $other->sex) {
            return null;
        }

        $review = false;
        foreach ([$own, $other] as $pet) {
            $applicable = $rules->filter(fn ($r) => $r->breed_id === null || $r->breed_id === $pet->breed_id);
            if ($applicable->isEmpty()) {
                $this->warnings[] = 'Insufficient data for a breeding assessment.';
            }
            foreach ($applicable as $rule) {
                $outcome = $this->gate($rule, $pet, $pet === $own ? $other : $own);
                if ($outcome === 'exclude') {
                    return null;
                }
                if ($outcome === 'unknown') {
                    $review = true;
                    $this->warnings[] = "A reviewed eligibility rule couldn’t be checked for {$pet->name}.";
                }
            }
        }

        $sexKnown = $own->sex !== 'unknown' && $other->sex !== 'unknown';
        $this->factor('Sex', $sexKnown ? 'Male and female pair.' : 'Sex isn’t known for both pets.', $sexKnown ?: null, 1);

        $intact = ($mine['reproductive_status'] ?? null) === 'intact' && ($theirs['reproductive_status'] ?? null) === 'intact';
        $this->factor('Reproductive status', $intact ? 'Both owners report their pet isn’t spayed or neutered.' : 'Not shared for both pets.', $intact ?: null, 1);

        $records = $other->healthRecords;
        $verified = $records->isNotEmpty() && $records->every(fn ($r) => $r->verification_status === 'verified');
        $this->factor('Health records', match (true) {
            $records->isEmpty() => 'None shared.',
            $verified => 'Shared records are professionally verified.',
            default => 'Some records shared, not all verified.',
        }, $verified ? true : null, 2);
        $this->rank += ! $verified && $records->isNotEmpty() ? 1 : 0;

        $pedigree = in_array($theirs['pedigree_source'] ?? null, ['owner_records', 'registry'], true);
        $this->factor('Pedigree', ($pedigree ? 'Owner reports pedigree records. ' : '').'Not enough information to assess relatedness.', null, 0);

        return $review ? 'vet_review' : 'more_info';
    }

    /** @return 'pass'|'exclude'|'unknown' */
    private function gate(object $rule, Pet $pet, Pet $partner): string
    {
        $months = $rule->parameters['months'] ?? null;
        $age = $pet->ageInMonths();

        $pass = match ($rule->key) {
            'min_age_months' => is_numeric($months) && $age !== null ? $age >= $months : null,
            'max_age_months' => is_numeric($months) && $age !== null ? $age <= $months : null,
            'same_breed_only' => $pet->breed_id && $partner->breed_id ? $pet->breed_id === $partner->breed_id : null,
            default => null,
        };

        return match ($pass) {
            true => 'pass', false => 'exclude', null => 'unknown'
        };
    }

    private function playdate(Pet $own, Pet $other, array $mine, array $theirs): string
    {
        $this->overlap('Availability', $mine['availability'] ?? [], $theirs['availability'] ?? [], 'Shared availability', 'No shared availability.');
        $this->closeness('Activity', PetOptions::COMMON['activity_level'], $own->activity_level, $other->activity_level);
        $this->closeness('Size', PetOptions::COMMON['size_category'], $own->size_category, $other->size_category);

        $a = $mine['play_style'] ?? 'unknown';
        $b = $theirs['play_style'] ?? 'unknown';
        if ($a === 'unknown' || $b === 'unknown') {
            $this->factor('Play style', 'Not shared for both pets.', null, 0);
        } else {
            $this->factor('Play style', $a === $b ? 'Same play style.' : 'Different play styles.', $a === $b, 1);
        }

        $vaccinated = $other->healthRecords->contains('record_type', 'vaccination');
        $this->factor('Vaccination', $vaccinated ? 'Vaccination record shared.' : 'No vaccination record shared.', $vaccinated ? true : null, 0.5);

        return $this->socialStatus();
    }

    private function companion(Pet $own, Pet $other, array $mine, array $theirs): string
    {
        $this->overlap('Temperament', $own->temperament_tags, $other->temperament_tags, 'Shared traits', 'Different temperaments.');
        $this->closeness('Activity', PetOptions::COMMON['activity_level'], $own->activity_level, $other->activity_level);

        $levels = ['limited', 'some', 'experienced'];
        $a = array_search($mine['socialization'] ?? null, $levels, true);
        $b = array_search($theirs['socialization'] ?? null, $levels, true);
        if ($a === false || $b === false) {
            $this->factor('Socialization', 'Not shared for both pets.', null, 0);
        } else {
            $limited = $a === 0 || $b === 0;
            $this->factor('Socialization', $limited ? 'Limited experience around other animals. Go slowly.' : 'Both have experience around other animals.', ! $limited, 1.5);
        }

        return $this->socialStatus();
    }

    private function socialStatus(): string
    {
        return collect($this->factors)->contains('outcome', 'match') ? 'profile_fit' : 'more_info';
    }

    private function overlap(string $label, array $a, array $b, string $yes, string $no): void
    {
        if (! $a || ! $b) {
            $this->factor($label, 'Not shared for both pets.', null, 0);

            return;
        }
        $shared = array_intersect($a, $b);
        $text = implode(', ', array_map(fn ($v) => str_replace('_', ' ', $v), $shared));
        $this->factor($label, $shared ? "{$yes}: {$text}." : $no, (bool) $shared, min(3, 1 + count($shared)));
    }

    private function closeness(string $label, array $scale, ?string $a, ?string $b): void
    {
        $gap = abs(array_search($a, $scale, true) - array_search($b, $scale, true));
        $noun = strtolower($label);
        match (true) {
            $gap === 0 => $this->factor($label, "Same {$noun}.", true, 2),
            $gap === 1 => $this->factor($label, "Similar {$noun}.", true, 1),
            default => $this->factor($label, "Quite different {$noun}.", false, 0),
        };
    }

    private function factor(string $label, string $detail, ?bool $match, float $weight): void
    {
        $this->factors[] = [
            'label' => $label,
            'detail' => $detail,
            'outcome' => match ($match) {
                true => 'match', false => 'mismatch', null => 'unknown'
            },
        ];
        if ($match) {
            $this->rank += $weight;
        }
    }
}

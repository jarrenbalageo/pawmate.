<?php

namespace App\Support;

use Illuminate\Validation\Rule;

/** Allowed values for pet profiles. Served to clients so both sides agree. */
class PetOptions
{
    public const MODES = ['breeding', 'playdate', 'companion'];

    public const COMMON = [
        'sex' => ['male', 'female', 'unknown'],
        'age_confidence' => ['exact', 'estimated', 'unknown'],
        'size_category' => ['toy', 'small', 'medium', 'large', 'giant'],
        'activity_level' => ['low', 'moderate', 'high'],
        'temperament_tags' => ['calm', 'friendly', 'playful', 'curious', 'shy', 'independent', 'affectionate', 'gentle', 'energetic', 'protective'],
        'record_type' => ['vaccination', 'health_screening', 'veterinary_clearance', 'hereditary_condition', 'other'],
    ];

    /** Field => list of choices, ['multi' => [...]], 'text', or 'int'. */
    public const DETAILS = [
        'breeding' => [
            'reproductive_status' => ['intact', 'spayed_neutered', 'unknown'],
            'pedigree_source' => ['none', 'owner_records', 'registry', 'unknown'],
            'registration_id' => 'text',
            'family_history' => 'text',
            'previous_breeding' => 'text',
        ],
        'playdate' => self::SOCIAL,
        'companion' => self::SOCIAL,
    ];

    private const SOCIAL = [
        'socialization' => ['limited', 'some', 'experienced', 'unknown'],
        'comfortable_with' => ['multi' => ['dogs', 'cats', 'other_animals', 'children']],
        'play_style' => ['gentle', 'chasing', 'wrestling', 'side_by_side', 'unknown'],
        'availability' => ['multi' => ['weekday_mornings', 'weekday_afternoons', 'weekday_evenings', 'weekends']],
        'meeting_radius_km' => 'int',
        'handling_notes' => 'text',
    ];

    /** Mode details other owners may see once sharing is on. Free text stays private. */
    public const SHAREABLE = [
        'breeding' => ['reproductive_status', 'pedigree_source'],
        'playdate' => ['socialization', 'comfortable_with', 'play_style', 'availability'],
        'companion' => ['socialization', 'comfortable_with', 'play_style', 'availability'],
    ];

    /** Mode-specific discovery filters, each drawn from COMMON or DETAILS. */
    public const FILTERS = [
        'breeding' => [],
        'playdate' => ['size_category', 'activity_level', 'play_style', 'availability'],
        'companion' => ['temperament_tags', 'socialization'],
    ];

    /** @return array<string, list<string>> */
    public static function filterChoices(string $mode): array
    {
        $choices = [];
        foreach (self::FILTERS[$mode] as $key) {
            $spec = self::COMMON[$key] ?? self::DETAILS[$mode][$key];
            $choices[$key] = array_values(array_diff($spec['multi'] ?? $spec, ['unknown']));
        }

        return $choices;
    }

    public static function detailRules(string $mode): array
    {
        $rules = ['details' => ['sometimes', 'array:'.implode(',', array_keys(self::DETAILS[$mode]))]];

        foreach (self::DETAILS[$mode] as $field => $spec) {
            $key = "details.{$field}";
            if (is_array($spec) && isset($spec['multi'])) {
                $rules[$key] = ['nullable', 'array', 'max:'.count($spec['multi'])];
                $rules["{$key}.*"] = ['string', 'distinct', Rule::in($spec['multi'])];
            } elseif (is_array($spec)) {
                $rules[$key] = ['nullable', Rule::in($spec)];
            } else {
                $rules[$key] = $spec === 'int'
                    ? ['nullable', 'integer', 'between:1,100']
                    : ['nullable', 'string', 'max:500'];
            }
        }

        return $rules;
    }
}

<?php

return [
    'auth_code' => [
        'ttl_minutes' => 15,
        'max_attempts' => 5,
        'resend_seconds' => 60,
    ],

    // Bumping a version makes every user accept that policy again.
    'policies' => [
        'required' => [
            'terms' => 'draft-1',
            'privacy' => 'draft-1',
            'community_rules' => 'draft-1',
            'animal_welfare' => 'draft-1',
        ],
        'optional' => [
            'health_records' => 'draft-1',
        ],
    ],
];

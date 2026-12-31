<?php

return [
    'auth_code' => [
        'ttl_minutes' => 15,
        'max_attempts' => 5,
        'resend_seconds' => 60,
    ],

    'pets' => [
        'max_per_owner' => 10,
        'max_photos' => 6,
        'max_documents' => 3,
    ],

    'photos' => [
        'disk' => env('PHOTO_DISK', 'local'),
        'max_kb' => 5120,
        // Honored only when APP_ENV=local. Set to false to try the admin photo queue.
        'auto_approve' => env('PHOTO_AUTO_APPROVE', true),
    ],

    'discovery' => [
        'default_distance_km' => 50,
        'per_page' => 20,
        'max_candidates' => 500,
    ],

    'admin_url' => env('ADMIN_URL', 'http://localhost:3000'),

    // Absolute path to a Firebase service account JSON. Defaults to storage/app/private/fcm.json.
    'push' => ['credentials' => env('FCM_CREDENTIALS')],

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

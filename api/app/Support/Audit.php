<?php

namespace App\Support;

use Illuminate\Support\Facades\Context;
use Illuminate\Support\Facades\DB;

class Audit
{
    public static function log(?string $actorId, string $action, string $type, ?string $id, ?string $reason = null, array $metadata = []): void
    {
        DB::table('audit_logs')->insert([
            'actor_id' => $actorId, 'action' => $action, 'subject_type' => $type, 'subject_id' => $id,
            'reason' => $reason, 'metadata' => json_encode((object) $metadata), 'request_id' => Context::get('request_id'),
        ]);
    }
}

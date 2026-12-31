<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

class Message extends Model
{
    use HasUuids;

    protected $guarded = [];

    // Keeps ordering stable for messages sent within the same second.
    protected $dateFormat = 'Y-m-d H:i:s.uP';

    protected function casts(): array
    {
        return ['read_at' => 'datetime'];
    }

    public function toApi(string $viewerId): array
    {
        $mine = $this->sender_id === $viewerId;

        return [
            'id' => $this->id,
            'client_id' => $mine ? $this->client_id : null,
            'body' => $this->body,
            'mine' => $mine,
            'read' => $this->read_at !== null,
            'sent_at' => $this->created_at->toIso8601String(),
        ];
    }
}

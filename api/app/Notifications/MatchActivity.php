<?php

namespace App\Notifications;

use App\Services\PushSender;
use Illuminate\Notifications\Notification;

/** In-app and push alert. Never carries message text, which could show on a lock screen. */
class MatchActivity extends Notification
{
    public function __construct(
        public readonly string $kind,
        public readonly string $matchId,
        public readonly string $petName,
    ) {}

    public function via(object $notifiable): array
    {
        return ['database', PushSender::class];
    }

    public function databaseType(object $notifiable): string
    {
        return $this->kind;
    }

    public function toArray(object $notifiable): array
    {
        return ['type' => $this->kind, 'match_id' => $this->matchId, 'title' => $this->title(), 'body' => $this->body()];
    }

    private function title(): string
    {
        return $this->kind === 'new_match' ? 'New match' : 'New message';
    }

    private function body(): string
    {
        return $this->kind === 'new_match' ? "You matched with {$this->petName}’s owner." : "{$this->petName}’s owner sent you a message.";
    }
}

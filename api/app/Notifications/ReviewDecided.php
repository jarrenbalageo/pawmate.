<?php

namespace App\Notifications;

use App\Services\PushSender;
use Illuminate\Notifications\Notification;

/** Generic on purpose: the outcome and health details stay inside the app. */
class ReviewDecided extends Notification
{
    public const TYPE = 'review_decided';

    public function __construct(public readonly string $petId, public readonly string $recordId) {}

    public function via(object $notifiable): array
    {
        return ['database', PushSender::class];
    }

    public function databaseType(object $notifiable): string
    {
        return self::TYPE;
    }

    public function toArray(object $notifiable): array
    {
        return [
            'type' => self::TYPE, 'pet_id' => $this->petId, 'record_id' => $this->recordId,
            'title' => 'Review update', 'body' => 'One of your verification requests has a result.',
        ];
    }
}

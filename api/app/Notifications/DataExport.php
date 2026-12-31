<?php

namespace App\Notifications;

use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class DataExport extends Notification
{
    public function __construct(public readonly array $data) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        $app = config('app.name');

        return (new MailMessage)
            ->subject("Your {$app} data")
            ->line("The attached file has a copy of your {$app} data. Photos and documents are listed but not included.")
            ->line("If you didn't ask for this, reset your password.")
            ->attachData(json_encode($this->data, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES), 'pawmate-data.json', ['mime' => 'application/json']);
    }
}

<?php

namespace App\Notifications;

use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/** Carries only a link, because email is less protected than the dashboard. */
class UrgentReport extends Notification
{
    public function __construct(public readonly string $reportId) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        $app = config('app.name');

        return (new MailMessage)->error()
            ->subject("Urgent report on {$app}")
            ->line('A new report needs urgent review.')
            ->action('Open report', rtrim(config('pawmate.admin_url'), '/')."/open/{$this->reportId}");
    }
}

<?php

namespace App\Notifications;

use App\Models\AuthCode;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class AuthCodeNotification extends Notification
{
    public function __construct(public readonly string $purpose, public readonly string $code) {}

    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        $app = config('app.name');
        $verify = $this->purpose === AuthCode::VERIFY_EMAIL;
        $minutes = config('pawmate.auth_code.ttl_minutes');

        return (new MailMessage)
            ->subject($verify ? "Your {$app} verification code" : "Your {$app} password reset code")
            ->line($verify ? 'Enter this code in the app to verify your email:' : 'Enter this code in the app to reset your password:')
            ->line("**{$this->code}**")
            ->line("The code expires in {$minutes} minutes. Don't share it with anyone.")
            ->line("If you didn't ask for this, you can ignore this email.");
    }
}

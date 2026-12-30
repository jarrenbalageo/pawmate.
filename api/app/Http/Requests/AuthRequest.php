<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Support\Str;
use Illuminate\Validation\Rules\Password;

class AuthRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        if (is_string($this->input('email'))) {
            $this->merge(['email' => Str::lower(trim($this->input('email')))]);
        }
    }

    public function rules(): array
    {
        $email = ['required', 'string', 'email', 'max:255'];
        $newPassword = ['required', 'string', 'max:72', Password::min(8)->letters()->numbers()];
        $code = ['required', 'string', 'digits:6'];
        $device = ['sometimes', 'string', 'max:80'];

        return match ($this->route()->getName()) {
            'auth.register' => ['email' => [...$email, 'unique:users,email'], 'password' => $newPassword, 'device_name' => $device],
            'auth.login' => ['email' => $email, 'password' => ['required', 'string', 'max:255'], 'device_name' => $device],
            'auth.forgot' => ['email' => $email],
            'auth.reset' => ['email' => $email, 'code' => $code, 'password' => $newPassword],
            'auth.verify' => ['code' => $code],
        };
    }
}

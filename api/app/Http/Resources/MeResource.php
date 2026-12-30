<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $versions = config('pawmate.policies.required');

        return [
            'id' => $this->id,
            'email' => $this->email,
            'email_verified' => $this->hasVerifiedEmail(),
            'pending_consents' => array_map(
                fn (string $type) => ['type' => $type, 'version' => $versions[$type]],
                $this->pendingConsents(),
            ),
        ];
    }
}

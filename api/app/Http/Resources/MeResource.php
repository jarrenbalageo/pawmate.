<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $versions = config('pawmate.policies.required');
        $profile = $this->ownerProfile;

        return [
            'id' => $this->id,
            'email' => $this->email,
            'email_verified' => $this->hasVerifiedEmail(),
            'pending_consents' => array_map(
                fn (string $type) => ['type' => $type, 'version' => $versions[$type]],
                $this->pendingConsents(),
            ),
            'health_records_consent' => [
                'type' => 'health_records',
                'version' => config('pawmate.policies.optional.health_records'),
                'granted' => $this->hasConsent('health_records'),
            ],
            'profile' => $profile ? [
                'display_name' => $profile->display_name,
                'city_or_service_area' => $profile->city_or_service_area,
                'location_precision' => $profile->location_precision,
                'identity_status' => $profile->identity_status,
                'photo_url' => $profile->photo_path
                    ? '/me/photo?v='.pathinfo($profile->photo_path, PATHINFO_FILENAME)
                    : null,
            ] : null,
        ];
    }
}

<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['email', 'password'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, HasUuids, Notifiable;

    public const PERMISSIONS = [
        'moderator' => ['moderate'],
        'reviewer' => ['verify'],
        'admin' => ['moderate', 'verify', 'audit'],
    ];

    protected $attributes = ['role' => 'owner', 'status' => 'active'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function consents(): HasMany
    {
        return $this->hasMany(Consent::class);
    }

    public function ownerProfile(): HasOne
    {
        return $this->hasOne(OwnerProfile::class);
    }

    public function pets(): HasMany
    {
        return $this->hasMany(Pet::class, 'owner_id');
    }

    public function hasConsent(string $type): bool
    {
        $versions = config('pawmate.policies.required') + config('pawmate.policies.optional');

        return $this->consents()->whereNull('withdrawn_at')
            ->where(['type' => $type, 'policy_version' => $versions[$type]])->exists();
    }

    /** @return list<string> */
    public function permissions(): array
    {
        return self::PERMISSIONS[$this->role] ?? [];
    }

    public function isActive(): bool
    {
        return $this->status === 'active';
    }

    /** @return list<string> Required policies not accepted at their current version. */
    public function pendingConsents(): array
    {
        $active = $this->consents()->whereNull('withdrawn_at')
            ->get(['type', 'policy_version'])
            ->map(fn (Consent $c) => "{$c->type}@{$c->policy_version}")
            ->all();

        $pending = [];
        foreach (config('pawmate.policies.required') as $type => $version) {
            if (! in_array("{$type}@{$version}", $active, true)) {
                $pending[] = $type;
            }
        }

        return $pending;
    }
}

<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['display_name', 'city_or_service_area', 'location_precision'])]
class OwnerProfile extends Model
{
    use HasUuids;

    protected $attributes = ['location_precision' => 'city', 'identity_status' => 'not_submitted'];
}

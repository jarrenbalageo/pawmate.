<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;

#[Fillable(['path', 'thumbnail_path', 'position'])]
class PetPhoto extends Model
{
    use HasUuids;

    protected $attributes = ['moderation_status' => 'pending'];
}

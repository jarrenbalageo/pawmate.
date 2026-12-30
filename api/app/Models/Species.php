<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Table;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Table('species')]
class Species extends Model
{
    public function breeds(): HasMany
    {
        return $this->hasMany(Breed::class)->orderBy('name');
    }
}

<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DatabaseSeeder extends Seeder
{
    // TODO(product): confirm the launch species and breed list.
    private const CATALOG = [
        'dog' => ['Dog', ['Aspin', 'Beagle', 'Chihuahua', 'Dachshund', 'German Shepherd', 'Golden Retriever', 'Japanese Spitz', 'Labrador Retriever', 'Pomeranian', 'Poodle', 'Pug', 'Shih Tzu', 'Siberian Husky']],
        'cat' => ['Cat', ['Bengal', 'British Shorthair', 'Maine Coon', 'Persian', 'Puspin', 'Ragdoll', 'Siamese', 'Sphynx']],
    ];

    public function run(): void
    {
        $now = now();
        foreach (self::CATALOG as $slug => [$name, $breeds]) {
            DB::table('species')->insertOrIgnore(['slug' => $slug, 'name' => $name, 'is_supported' => true, 'created_at' => $now, 'updated_at' => $now]);
            $speciesId = DB::table('species')->where('slug', $slug)->value('id');
            DB::table('breeds')->insertOrIgnore(array_map(
                fn (string $breed) => ['species_id' => $speciesId, 'name' => $breed, 'created_at' => $now, 'updated_at' => $now],
                $breeds,
            ));
        }
    }
}

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('species', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 50)->unique();
            $table->string('name', 80);
            $table->boolean('is_supported')->default(false);
            $table->timestampsTz();
        });

        Schema::create('breeds', function (Blueprint $table) {
            $table->id();
            $table->foreignId('species_id')->constrained()->cascadeOnDelete();
            $table->string('name', 120);
            $table->timestampsTz();
            $table->unique(['species_id', 'name']);
            $table->unique(['id', 'species_id']);
        });

        // Rules apply only once a qualified reviewer has approved them.
        Schema::create('eligibility_rules', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignId('species_id')->constrained()->cascadeOnDelete();
            $table->foreignId('breed_id')->nullable()->constrained()->cascadeOnDelete();
            $table->string('key', 80);
            $table->unsignedInteger('version')->default(1);
            $table->jsonb('parameters');
            $table->text('source')->nullable();
            $table->string('reviewed_by')->nullable();
            $table->timestampTz('reviewed_at')->nullable();
            $table->timestampTz('retired_at')->nullable();
            $table->timestampsTz();
        });
        DB::statement('CREATE UNIQUE INDEX eligibility_rules_version_unique ON eligibility_rules (species_id, breed_id, key, version) NULLS NOT DISTINCT');

        Schema::create('pets', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('owner_id')->constrained('users')->cascadeOnDelete();
            $table->string('name', 80);
            $table->foreignId('species_id')->nullable()->constrained();
            $table->foreignId('breed_id')->nullable();
            $table->string('breed_name', 120)->nullable();
            $table->string('sex', 20)->nullable();
            $table->date('date_of_birth')->nullable();
            $table->string('age_confidence', 20)->nullable();
            $table->string('size_category', 20)->nullable();
            $table->string('city_or_service_area', 120)->nullable();
            // Coarsened before storage; never serialized to clients.
            $table->geography('discovery_location', 'point', 4326)->nullable();
            $table->jsonb('temperament_tags')->default('[]');
            $table->string('activity_level', 20)->nullable();
            $table->text('bio')->nullable();
            $table->string('profile_status', 20)->default('draft');
            $table->timestampsTz();
            $table->foreign(['breed_id', 'species_id'])->references(['id', 'species_id'])->on('breeds');
            $table->spatialIndex('discovery_location');
            $table->index('owner_id');
            $table->index(['species_id', 'profile_status']);
        });
        DB::statement("ALTER TABLE pets ADD CONSTRAINT pets_status_check CHECK (profile_status IN ('draft','active','paused','suspended'))");
        DB::statement("ALTER TABLE pets ADD CONSTRAINT pets_sex_check CHECK (sex IN ('male','female','unknown'))");
        DB::statement("ALTER TABLE pets ADD CONSTRAINT pets_age_check CHECK (age_confidence IN ('exact','estimated','unknown'))");

        Schema::create('pet_photos', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('pet_id')->constrained()->cascadeOnDelete();
            $table->string('path');
            $table->string('thumbnail_path')->nullable();
            $table->unsignedSmallInteger('position')->default(0);
            $table->string('moderation_status', 20)->default('pending');
            $table->timestampsTz();
            $table->index(['pet_id', 'position']);
        });
        DB::statement("ALTER TABLE pet_photos ADD CONSTRAINT pet_photos_moderation_check CHECK (moderation_status IN ('pending','approved','rejected'))");

        Schema::create('pet_modes', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('pet_id')->constrained()->cascadeOnDelete();
            $table->string('mode', 20);
            $table->boolean('is_active')->default(false);
            $table->jsonb('details')->default('{}');
            $table->timestampsTz();
            $table->unique(['pet_id', 'mode']);
        });
        DB::statement("ALTER TABLE pet_modes ADD CONSTRAINT pet_modes_mode_check CHECK (mode IN ('breeding','playdate','companion'))");

        Schema::create('pet_preferences', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('pet_mode_id')->unique()->constrained()->cascadeOnDelete();
            $table->unsignedSmallInteger('max_distance_km')->nullable();
            $table->unsignedSmallInteger('min_age_months')->nullable();
            $table->unsignedSmallInteger('max_age_months')->nullable();
            $table->jsonb('filters')->default('{}');
            $table->timestampsTz();
        });
        DB::statement('ALTER TABLE pet_preferences ADD CONSTRAINT pet_preferences_age_check CHECK (min_age_months <= max_age_months)');
    }

    public function down(): void
    {
        foreach (['pet_preferences', 'pet_modes', 'pet_photos', 'pets', 'eligibility_rules', 'breeds', 'species'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};

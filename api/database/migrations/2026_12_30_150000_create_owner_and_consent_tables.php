<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('owner_profiles', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('display_name', 80);
            $table->text('phone')->nullable(); // encrypted by the model
            $table->timestampTz('phone_verified_at')->nullable();
            $table->string('city_or_service_area', 120)->nullable();
            $table->string('location_precision', 20)->default('city');
            $table->string('photo_path')->nullable();
            $table->string('identity_status', 20)->default('not_submitted');
            $table->jsonb('privacy_settings')->default('{}');
            $table->timestampsTz();
        });
        DB::statement("ALTER TABLE owner_profiles ADD CONSTRAINT owner_profiles_precision_check CHECK (location_precision IN ('city','approximate'))");
        DB::statement("ALTER TABLE owner_profiles ADD CONSTRAINT owner_profiles_identity_check CHECK (identity_status IN ('not_submitted','submitted','under_review','verified','rejected','expired','revoked'))");

        // Append-only history: a withdrawal sets withdrawn_at on the grant.
        Schema::create('consents', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->string('type', 30);
            $table->string('policy_version', 30);
            $table->timestampTz('granted_at');
            $table->timestampTz('withdrawn_at')->nullable();
            $table->index(['user_id', 'type']);
        });
        DB::statement("ALTER TABLE consents ADD CONSTRAINT consents_type_check CHECK (type IN ('terms','privacy','community_rules','animal_welfare','health_records'))");
        DB::statement('CREATE UNIQUE INDEX consents_one_active ON consents (user_id, type, policy_version) WHERE withdrawn_at IS NULL');
    }

    public function down(): void
    {
        Schema::dropIfExists('consents');
        Schema::dropIfExists('owner_profiles');
    }
};

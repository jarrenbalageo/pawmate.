<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Copied from the verification so expiry applies on read, without a scheduler.
        Schema::table('health_records', fn (Blueprint $table) => $table->timestampTz('verification_expires_at')->nullable());
        DB::statement("CREATE UNIQUE INDEX verifications_one_open ON veterinary_verifications (health_record_id) WHERE status IN ('submitted','under_review')");
    }

    public function down(): void
    {
        DB::statement('DROP INDEX verifications_one_open');
        Schema::table('health_records', fn (Blueprint $table) => $table->dropColumn('verification_expires_at'));
    }
};

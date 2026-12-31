<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Revoking a session also stops push to that device.
        Schema::table('device_tokens', fn (Blueprint $table) => $table->foreignId('access_token_id')->nullable()->unique()
            ->constrained('personal_access_tokens')->cascadeOnDelete());
    }

    public function down(): void
    {
        Schema::table('device_tokens', fn (Blueprint $table) => $table->dropConstrainedForeignId('access_token_id'));
    }
};

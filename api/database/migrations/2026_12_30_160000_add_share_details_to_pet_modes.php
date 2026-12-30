<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Existing details were entered as private, so sharing is opt-in.
        Schema::table('pet_modes', fn (Blueprint $table) => $table->boolean('share_details')->default(false));
    }

    public function down(): void
    {
        Schema::table('pet_modes', fn (Blueprint $table) => $table->dropColumn('share_details'));
    }
};

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('swipes', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('pet_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('target_pet_id')->constrained('pets')->cascadeOnDelete();
            $table->string('mode', 20);
            $table->string('action', 10);
            $table->timestampsTz();
            $table->unique(['pet_id', 'mode', 'target_pet_id']);
            $table->index(['target_pet_id', 'mode', 'action']);
        });
        DB::statement("ALTER TABLE swipes ADD CONSTRAINT swipes_mode_check CHECK (mode IN ('breeding','playdate','companion'))");
        DB::statement("ALTER TABLE swipes ADD CONSTRAINT swipes_action_check CHECK (action IN ('like','pass'))");
        DB::statement('ALTER TABLE swipes ADD CONSTRAINT swipes_not_self CHECK (pet_id <> target_pet_id)');

        // Ordered pair makes a match unique regardless of swipe direction.
        Schema::create('matches', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('pet_a_id')->constrained('pets')->cascadeOnDelete();
            $table->foreignUuid('pet_b_id')->constrained('pets')->cascadeOnDelete();
            $table->string('mode', 20);
            $table->timestampTz('ended_at')->nullable();
            $table->foreignUuid('ended_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('end_reason', 20)->nullable();
            $table->timestampsTz();
            $table->unique(['pet_a_id', 'pet_b_id', 'mode']);
            $table->index('pet_b_id');
        });
        DB::statement('ALTER TABLE matches ADD CONSTRAINT matches_ordered_pair CHECK (pet_a_id < pet_b_id)');
        DB::statement("ALTER TABLE matches ADD CONSTRAINT matches_mode_check CHECK (mode IN ('breeding','playdate','companion'))");
        DB::statement("ALTER TABLE matches ADD CONSTRAINT matches_end_reason_check CHECK (end_reason IN ('unmatched','blocked','moderated'))");

        Schema::create('conversations', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('match_id')->unique()->constrained()->cascadeOnDelete();
            $table->timestampTz('last_message_at')->nullable()->index();
            $table->timestampsTz();
        });

        Schema::create('messages', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('conversation_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('sender_id')->constrained('users')->cascadeOnDelete();
            $table->uuid('client_id')->nullable();
            $table->text('body')->nullable();
            $table->timestampTz('read_at')->nullable();
            $table->timestampsTz();
            $table->unique(['sender_id', 'client_id']);
            $table->index(['conversation_id', 'created_at']);
        });

        Schema::create('message_attachments', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('message_id')->index()->constrained()->cascadeOnDelete();
            $table->string('path');
            $table->string('mime_type', 100);
            $table->unsignedInteger('size_bytes');
            $table->string('moderation_status', 20)->default('pending');
            $table->timestampsTz();
        });

        Schema::create('notifications', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('type');
            $table->uuidMorphs('notifiable');
            $table->text('data');
            $table->timestampTz('read_at')->nullable();
            $table->timestampsTz();
        });

        Schema::create('device_tokens', function (Blueprint $table) {
            $table->id();
            $table->foreignUuid('user_id')->index()->constrained()->cascadeOnDelete();
            $table->string('token', 512)->unique();
            $table->string('platform', 10);
            $table->timestampsTz();
        });
    }

    public function down(): void
    {
        foreach (['device_tokens', 'notifications', 'message_attachments', 'messages', 'conversations', 'matches', 'swipes'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};

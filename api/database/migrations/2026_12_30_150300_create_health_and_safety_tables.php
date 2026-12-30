<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    private const VERIFICATION = "('not_submitted','submitted','under_review','verified','rejected','expired','revoked')";

    public function up(): void
    {
        Schema::create('health_records', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('pet_id')->index()->constrained()->cascadeOnDelete();
            $table->string('record_type', 40);
            $table->string('name', 160);
            $table->string('result_category', 40)->nullable();
            $table->date('recorded_on')->nullable();
            $table->string('issuer', 160)->nullable();
            $table->date('review_due_on')->nullable();
            $table->text('notes')->nullable();
            $table->string('source', 30)->default('owner_provided');
            $table->string('verification_status', 20)->default('not_submitted');
            $table->boolean('share_summary')->default(false);
            $table->timestampsTz();
        });
        DB::statement("ALTER TABLE health_records ADD CONSTRAINT health_records_source_check CHECK (source IN ('owner_provided','document_uploaded','professionally_verified'))");
        DB::statement('ALTER TABLE health_records ADD CONSTRAINT health_records_verification_check CHECK (verification_status IN '.self::VERIFICATION.')');

        Schema::create('health_record_documents', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('health_record_id')->index()->constrained()->cascadeOnDelete();
            $table->string('disk', 40)->default('local');
            $table->string('path');
            $table->string('mime_type', 100);
            $table->unsignedInteger('size_bytes');
            $table->timestampsTz();
        });

        Schema::create('veterinary_verifications', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('pet_id')->index()->constrained()->cascadeOnDelete();
            $table->foreignUuid('health_record_id')->nullable()->constrained()->cascadeOnDelete();
            $table->string('status', 20)->default('submitted')->index();
            $table->text('scope')->nullable();
            $table->string('professional_reference')->nullable();
            $table->foreignUuid('reviewer_id')->nullable()->constrained('users')->nullOnDelete();
            $table->text('decision_reason')->nullable();
            $table->jsonb('evidence_reviewed')->default('[]');
            $table->timestampTz('decided_at')->nullable();
            $table->timestampTz('expires_at')->nullable();
            $table->timestampsTz();
        });
        DB::statement('ALTER TABLE veterinary_verifications ADD CONSTRAINT verifications_status_check CHECK (status IN '.self::VERIFICATION.')');
        DB::statement("ALTER TABLE veterinary_verifications ADD CONSTRAINT verifications_decision_check CHECK (status NOT IN ('verified','rejected','revoked') OR (decision_reason IS NOT NULL AND decided_at IS NOT NULL))");

        Schema::create('reports', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('reporter_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('subject_type', 30);
            $table->uuid('subject_id');
            $table->string('reason', 50);
            $table->text('details')->nullable();
            $table->jsonb('evidence')->default('{}');
            $table->string('priority', 20)->default('normal');
            $table->string('status', 20)->default('open');
            $table->foreignUuid('assigned_to')->nullable()->constrained('users')->nullOnDelete();
            $table->timestampTz('resolved_at')->nullable();
            $table->timestampsTz();
            $table->index(['subject_type', 'subject_id']);
            $table->index(['status', 'priority']);
        });
        DB::statement("ALTER TABLE reports ADD CONSTRAINT reports_subject_check CHECK (subject_type IN ('user','pet','pet_photo','message','match'))");
        DB::statement("ALTER TABLE reports ADD CONSTRAINT reports_status_check CHECK (status IN ('open','in_review','escalated','resolved','dismissed'))");
        DB::statement("ALTER TABLE reports ADD CONSTRAINT reports_priority_check CHECK (priority IN ('normal','urgent'))");

        Schema::create('blocks', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('blocker_id')->constrained('users')->cascadeOnDelete();
            $table->foreignUuid('blocked_id')->index()->constrained('users')->cascadeOnDelete();
            $table->timestampsTz();
            $table->unique(['blocker_id', 'blocked_id']);
        });
        DB::statement('ALTER TABLE blocks ADD CONSTRAINT blocks_not_self CHECK (blocker_id <> blocked_id)');

        Schema::create('moderation_actions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('report_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignUuid('moderator_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('subject_type', 30);
            $table->uuid('subject_id');
            $table->string('action', 40);
            $table->text('reason');
            $table->timestampTz('expires_at')->nullable();
            $table->timestampsTz();
            $table->index(['subject_type', 'subject_id']);
        });

        // No foreign keys, so history survives deletion of the actor or subject.
        Schema::create('audit_logs', function (Blueprint $table) {
            $table->id();
            $table->uuid('actor_id')->nullable()->index();
            $table->string('action', 80);
            $table->string('subject_type', 30)->nullable();
            $table->uuid('subject_id')->nullable();
            $table->text('reason')->nullable();
            $table->jsonb('metadata')->default('{}');
            $table->string('request_id', 64)->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->index(['subject_type', 'subject_id']);
        });
        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION audit_logs_immutable() RETURNS trigger AS $$
            BEGIN
                RAISE EXCEPTION 'audit_logs is append-only';
            END;
            $$ LANGUAGE plpgsql;
            CREATE TRIGGER audit_logs_immutable BEFORE UPDATE OR DELETE OR TRUNCATE ON audit_logs
            FOR EACH STATEMENT EXECUTE FUNCTION audit_logs_immutable();
            SQL);
    }

    public function down(): void
    {
        foreach (['audit_logs', 'moderation_actions', 'blocks', 'reports', 'veterinary_verifications', 'health_record_documents', 'health_records'] as $table) {
            Schema::dropIfExists($table);
        }
        DB::statement('DROP FUNCTION IF EXISTS audit_logs_immutable()');
    }
};

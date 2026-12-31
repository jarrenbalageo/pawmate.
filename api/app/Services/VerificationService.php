<?php

namespace App\Services;

use App\Models\HealthRecord;
use App\Models\HealthRecordDocument;
use App\Models\Pet;
use App\Models\User;
use App\Models\Verification;
use App\Notifications\ReviewDecided;
use App\Support\ApiException;
use App\Support\Audit;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

/** Owns every change to a health record's source and verification state. */
class VerificationService
{
    public const SCOPE = 'The uploaded document matches the details on this record.';

    public function __construct(private readonly PhotoStorage $storage) {}

    /** Runs $change on a locked record. */
    public function locked(HealthRecord $record, \Closure $change): mixed
    {
        return DB::transaction(fn () => $change(HealthRecord::whereKey($record->id)->lockForUpdate()->firstOrFail()));
    }

    /** Call inside locked() whenever the reviewed content changes. */
    public function reset(HealthRecord $record, string $reason, ?string $actorId = null): void
    {
        $this->cancelOpen($record, $reason, $actorId);
        if ($record->verification_status === 'verified') {
            $this->audit($actorId, 'verification.reset', $record->id, $reason);
        }
        $record->forceFill([
            'source' => $record->documents()->exists() ? 'document_uploaded' : 'owner_provided',
            'verification_status' => 'not_submitted',
            'verification_expires_at' => null,
        ])->save();
    }

    public function cancelFor(User $owner): void
    {
        $records = HealthRecord::whereIn('pet_id', $owner->pets()->select('id'))
            ->whereIn('verification_status', Verification::OPEN)->lockForUpdate()->get();
        foreach ($records as $record) {
            $this->reset($record, 'consent_withdrawn', $owner->id);
        }
    }

    public function submit(HealthRecord $record, string $actorId): void
    {
        $this->locked($record, function (HealthRecord $record) use ($actorId) {
            if (in_array($record->status(), [...Verification::OPEN, 'verified'], true)) {
                throw new ApiException(409, 'verification_exists', 'This record is already submitted or verified.');
            }
            if (! $record->documents()->exists()) {
                throw new ApiException(422, 'document_required', 'Add a document before requesting verification.');
            }
            $verification = $record->verifications()->create(['pet_id' => $record->pet_id, 'scope' => self::SCOPE]);
            $record->forceFill(['verification_status' => 'submitted', 'verification_expires_at' => null])->save();
            $this->audit($actorId, 'verification.submitted', $record->id, null, ['verification_id' => $verification->id]);
        });
    }

    public function decide(Verification $verification, User $reviewer, string $decision, string $reason, ?CarbonInterface $expires = null): void
    {
        $owner = Pet::findOrFail($verification->pet_id)->owner;
        if (! in_array($reviewer->role, ['reviewer', 'admin'], true) || ! $reviewer->isActive() || $reviewer->id === $owner->id) {
            throw new ApiException(403, 'forbidden', 'That user can’t review this record.');
        }
        if (trim($reason) === '') {
            throw new ApiException(422, 'validation_failed', 'A reason is required.');
        }

        $this->locked($verification->record, function (HealthRecord $record) use ($verification, $reviewer, $decision, $reason, $expires, $owner) {
            $verification = Verification::find($verification->id);
            $allowed = match ($decision) {
                'verified', 'rejected' => in_array($verification?->status, Verification::OPEN, true),
                'revoked' => $verification?->status === 'verified' && $record->status() === 'verified'
                    && $record->verifications()->first()?->id === $verification->id,
                default => false,
            };
            if (! $allowed) {
                throw new ApiException(409, 'verification_closed', 'This request can no longer take that decision.');
            }
            if ($decision === 'verified' && ! $owner->hasConsent('health_records')) {
                throw new ApiException(403, 'health_consent_required', 'The owner has no current health records consent.');
            }

            $expires = $decision === 'verified' ? $expires : null;
            $evidence = $decision === 'revoked' ? $verification->evidence_reviewed : $record->documents()->pluck('id')->all();
            $verification->forceFill([
                'status' => $decision, 'reviewer_id' => $reviewer->id, 'decision_reason' => $reason,
                'evidence_reviewed' => $evidence, 'decided_at' => now(), 'expires_at' => $expires,
            ])->save();
            $record->forceFill([
                'verification_status' => $decision, 'verification_expires_at' => $expires,
                'source' => $decision === 'verified' ? 'professionally_verified' : 'document_uploaded',
            ])->save();
            $this->audit($reviewer->id, "verification.{$decision}", $record->id, $reason, [
                'verification_id' => $verification->id, 'evidence' => $evidence, 'expires_at' => $expires?->toIso8601String(),
            ]);
        });

        if ($owner->isActive() && $owner->hasConsent('health_records')) {
            $owner->notify(new ReviewDecided($verification->pet_id, $verification->health_record_id));
        }
    }

    /** @return list<string> */
    public function paths(Builder $records): array
    {
        return HealthRecordDocument::whereIn('health_record_id', $records->select('id'))->pluck('path')->all();
    }

    public function deleteFiles(array $paths): void
    {
        $this->storage->delete(...$paths);
    }

    private function cancelOpen(HealthRecord $record, string $reason, ?string $actorId): void
    {
        foreach ($record->verifications()->whereIn('status', Verification::OPEN)->get() as $verification) {
            $this->audit($actorId, 'verification.cancelled', $record->id, $reason, ['verification_id' => $verification->id]);
            $verification->delete();
        }
    }

    private function audit(?string $actorId, string $action, string $recordId, ?string $reason, array $metadata = []): void
    {
        Audit::log($actorId, $action, 'health_record', $recordId, $reason, $metadata);
    }
}

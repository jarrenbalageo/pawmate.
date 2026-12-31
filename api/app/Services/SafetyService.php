<?php

namespace App\Services;

use App\Models\Block;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\Pet;
use App\Models\PetMatch;
use App\Models\Report;
use App\Models\User;
use App\Support\ApiException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class SafetyService
{
    public const ACTIONS = ['dismiss', 'suspend_pet', 'suspend_account', 'ban_account', 'restore'];

    public function __construct(private readonly DiscoveryService $discovery) {}

    /**
     * Finds the other party's pet behind something the viewer has seen. 404 otherwise.
     *
     * @return array{0: Pet, 1: ?Message}
     */
    public function subject(string $viewerId, string $type, string $id): array
    {
        $message = null;
        if ($type === 'message') {
            $message = Message::where('sender_id', '!=', $viewerId)->findOrFail($id);
            $id = Conversation::whereKey($message->conversation_id)->value('match_id');
        }
        if ($type !== 'pet') {
            return [PetMatch::involving($viewerId)->with(['petA', 'petB'])->findOrFail($id)->sides($viewerId)[1], $message];
        }

        // Past matches stay reportable after the pet is hidden.
        $pet = $this->discovery->visibleTo($viewerId)->where('pets.id', $id)->first()
            ?? (PetMatch::involving($viewerId)->where(fn ($q) => $q->where('pet_a_id', $id)->orWhere('pet_b_id', $id))->exists()
                ? Pet::where('owner_id', '!=', $viewerId)->find($id) : null);
        abort_unless($pet, 404);

        return [$pet, null];
    }

    public function block(string $blockerId, string $blockedId): Block
    {
        return DB::transaction(function () use ($blockerId, $blockedId) {
            $block = Block::firstOrCreate(['blocker_id' => $blockerId, 'blocked_id' => $blockedId]);
            $theirs = Pet::where('owner_id', $blockedId)->select('id');
            PetMatch::involving($blockerId)->whereNull('ended_at')
                ->where(fn ($q) => $q->whereIn('pet_a_id', $theirs)->orWhereIn('pet_b_id', $theirs))
                ->update(['ended_at' => now(), 'ended_by' => $blockerId, 'end_reason' => 'blocked']);

            return $block;
        });
    }

    public function report(string $reporterId, array $data): Report
    {
        [$pet, $message] = $this->subject($reporterId, $data['subject_type'], $data['subject_id']);
        $key = ['reporter_id' => $reporterId, 'subject_type' => $data['subject_type'], 'subject_id' => $data['subject_id']];

        return DB::transaction(function () use ($reporterId, $data, $pet, $message, $key) {
            User::whereKey($reporterId)->lockForUpdate()->first();
            $report = Report::where($key)->whereIn('status', Report::OPEN)->first() ?? Report::create($key + [
                'reason' => $data['reason'],
                'details' => $data['details'] ?? null,
                'priority' => in_array($data['reason'], Report::URGENT, true) ? 'urgent' : 'normal',
                // Survives deletion of the reported account, pet, or message.
                'evidence' => array_filter([
                    'owner_id' => $pet->owner_id,
                    'owner_name' => $pet->owner->ownerProfile?->display_name,
                    'pet_id' => $pet->id,
                    'pet_name' => $pet->name,
                    'pet_bio' => $pet->bio,
                    'message' => $message?->body,
                    'sent_at' => $message?->created_at->toIso8601String(),
                ], fn ($v) => $v !== null),
            ]);
            if ($data['block'] ?? false) {
                $this->block($reporterId, $pet->owner_id);
            }

            return $report;
        });
    }

    public function moderate(Report $report, User $moderator, string $action, string $reason): void
    {
        $ownerId = $report->evidence['owner_id'] ?? null;
        $petId = $report->evidence['pet_id'] ?? null;
        $owner = User::find($ownerId);

        if (! in_array($moderator->role, ['moderator', 'admin'], true) || ! $moderator->isActive()
            || in_array($moderator->id, [$ownerId, $report->reporter_id], true)
            || ($owner && $owner->role !== 'owner' && $moderator->role !== 'admin')) {
            throw new ApiException(403, 'forbidden', 'That user can’t moderate this report.');
        }
        if (trim($reason) === '' || ! in_array($action, self::ACTIONS, true)) {
            throw new ApiException(422, 'validation_failed', 'A valid action and a reason are required.');
        }

        DB::transaction(function () use ($report, $moderator, $action, $reason, $owner, $ownerId, $petId) {
            $report = Report::whereKey($report->id)->lockForUpdate()->firstOrFail();
            [$type, $id] = match ($action) {
                'dismiss' => [$report->subject_type, $report->subject_id],
                'suspend_pet' => ['pet', $petId],
                'restore' => $this->restorable($report),
                default => ['user', $ownerId],
            };
            if ($action !== 'restore' && ! in_array($report->status, Report::OPEN, true)) {
                throw new ApiException(409, 'report_closed', 'This report is already closed.');
            }
            $pet = $type === 'pet' ? Pet::find($id) : null;
            if ($action !== 'dismiss' && ! ($type === 'pet' ? $pet : $owner)) {
                throw new ApiException(404, 'not_found', 'The reported account or pet no longer exists.');
            }

            match ($action) {
                'dismiss' => null,
                'suspend_pet' => $pet->forceFill(['profile_status' => 'suspended'])->save(),
                'suspend_account', 'ban_account' => $this->restrict($owner, $action === 'ban_account' ? 'banned' : 'suspended'),
                // A restored pet comes back paused so its owner chooses when to show it again.
                'restore' => $pet ? $pet->forceFill(['profile_status' => 'paused'])->save() : $owner->forceFill(['status' => 'active'])->save(),
            };

            if ($action !== 'restore') {
                $report->update([
                    'status' => $action === 'dismiss' ? 'dismissed' : 'resolved',
                    'assigned_to' => $moderator->id, 'resolved_at' => now(),
                ]);
            }
            $subject = ['subject_type' => $type, 'subject_id' => $id, 'reason' => $reason];
            DB::table('moderation_actions')->insert($subject + [
                'id' => (string) Str::uuid7(), 'report_id' => $report->id, 'moderator_id' => $moderator->id,
                'action' => $action, 'created_at' => now(), 'updated_at' => now(),
            ]);
            DB::table('audit_logs')->insert($subject + [
                'actor_id' => $moderator->id, 'action' => "moderation.{$action}",
                'metadata' => json_encode(['report_id' => $report->id]),
            ]);
        });
    }

    private function restrict(User $owner, string $status): void
    {
        if ($owner->status !== 'banned') {
            $owner->forceFill(['status' => $status])->save();
        }
        // Ends sessions and, with them, push delivery.
        $owner->tokens()->delete();
    }

    private function restorable(Report $report): array
    {
        $last = DB::table('moderation_actions')->where('report_id', $report->id)->orderByDesc('id')->first();
        if (! $last || ! in_array($last->action, ['suspend_pet', 'suspend_account', 'ban_account'], true)) {
            throw new ApiException(409, 'report_closed', 'This report has nothing to restore.');
        }

        return [$last->subject_type, $last->subject_id];
    }
}

<?php

namespace App\Services;

use App\Models\Block;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\Pet;
use App\Models\PetMatch;
use App\Models\PetPhoto;
use App\Models\Report;
use App\Models\User;
use App\Notifications\UrgentReport;
use App\Support\ApiException;
use App\Support\Audit;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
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

        $report = DB::transaction(function () use ($reporterId, $data, $pet, $message, $key) {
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

        if ($report->wasRecentlyCreated && $report->priority === 'urgent') {
            defer(fn () => $this->alertStaff($report, [$reporterId, $pet->owner_id]));
        }

        return $report;
    }

    private function alertStaff(Report $report, array $involved): void
    {
        $roles = array_keys(array_filter(User::PERMISSIONS, fn ($p) => in_array('moderate', $p, true)));
        $staff = User::whereIn('role', $roles)->where('status', 'active')->whereNotNull('email_verified_at')
            ->whereNotIn('id', $involved)->get();
        if ($staff->isEmpty()) {
            Log::warning('No staff to alert about an urgent report', ['report_id' => $report->id]);
        }
        foreach ($staff as $user) {
            try {
                $user->notify(new UrgentReport($report->id));
            } catch (\Throwable $e) {
                Log::error('Urgent report alert failed', ['report_id' => $report->id, 'user_id' => $user->id, 'error' => $e::class]);
            }
        }
    }

    public function moderate(Report $report, User $moderator, string $action, string $reason): void
    {
        $ownerId = $report->evidence['owner_id'] ?? null;
        $petId = $report->evidence['pet_id'] ?? null;
        $owner = User::find($ownerId);

        $this->authorize($moderator, $ownerId, $owner, $report->reporter_id);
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
            $this->record($moderator, $type, $id, $action, $reason, $report->id);
        });
    }

    /** Moderates an account, pet, or photo directly, outside any report. */
    public function act(User $moderator, User|Pet|PetPhoto $subject, string $action, string $reason): void
    {
        [$type, $owner] = match (true) {
            $subject instanceof User => ['user', $subject],
            $subject instanceof Pet => ['pet', $subject->owner],
            default => ['pet_photo', $subject->pet->owner],
        };
        $this->authorize($moderator, $owner->id, $owner);

        DB::transaction(function () use ($moderator, $subject, $action, $reason, $type) {
            $subject = $subject::whereKey($subject->id)->lockForUpdate()->firstOrFail();
            $allowed = match (true) {
                $subject instanceof User => self::accountActions($subject),
                $subject instanceof Pet => self::petActions($subject),
                default => self::photoActions($subject),
            };
            if (! in_array($action, $allowed, true)) {
                throw new ApiException(409, 'action_unavailable', 'That action is no longer available.');
            }

            match ($action) {
                'suspend_account' => $this->restrict($subject, 'suspended'),
                'ban_account' => $this->restrict($subject, 'banned'),
                'suspend_pet' => $subject->forceFill(['profile_status' => 'suspended'])->save(),
                'restore' => $subject instanceof Pet
                    ? $subject->forceFill(['profile_status' => 'paused'])->save()
                    : $subject->forceFill(['status' => 'active'])->save(),
                default => $subject->forceFill(['moderation_status' => $action === 'approve_photo' ? 'approved' : 'rejected'])->save(),
            };
            if ($subject instanceof PetPhoto) {
                $subject->pet->enforceCompleteness();
            }
            $this->record($moderator, $type, $subject->id, $action, $reason);
        });
    }

    public static function accountActions(User $user): array
    {
        return match ($user->status) {
            'active' => ['suspend_account', 'ban_account'],
            'suspended' => ['restore', 'ban_account'],
            default => ['restore'],
        };
    }

    public static function petActions(Pet $pet): array
    {
        return [$pet->profile_status === 'suspended' ? 'restore' : 'suspend_pet'];
    }

    public static function photoActions(PetPhoto $photo): array
    {
        return match ($photo->moderation_status) {
            'approved' => ['reject_photo'],
            'rejected' => ['approve_photo'],
            default => ['approve_photo', 'reject_photo'],
        };
    }

    public function reportActions(Report $report): array
    {
        $owner = User::find($report->evidence['owner_id'] ?? null);
        $pet = Pet::find($report->evidence['pet_id'] ?? null);
        if (in_array($report->status, Report::OPEN, true)) {
            return array_values(array_filter([
                'dismiss',
                $pet && $pet->profile_status !== 'suspended' ? 'suspend_pet' : null,
                ...($owner ? array_diff(self::accountActions($owner), ['restore']) : []),
            ]));
        }
        $last = DB::table('moderation_actions')->where('report_id', $report->id)->orderByDesc('id')->first();
        $open = match ($last?->action) {
            'suspend_pet' => $pet?->profile_status === 'suspended',
            'suspend_account', 'ban_account' => $owner && ! $owner->isActive(),
            default => false,
        };

        return $open ? ['restore'] : [];
    }

    private function authorize(User $moderator, ?string $ownerId, ?User $owner, ?string $reporterId = null): void
    {
        if (! in_array('moderate', $moderator->permissions(), true) || ! $moderator->isActive()
            || in_array($moderator->id, [$ownerId, $reporterId], true)
            || ($owner && $owner->role !== 'owner' && $moderator->role !== 'admin')) {
            throw new ApiException(403, 'forbidden', 'That user can’t moderate this.');
        }
    }

    private function record(User $moderator, string $type, string $id, string $action, string $reason, ?string $reportId = null): void
    {
        DB::table('moderation_actions')->insert([
            'id' => (string) Str::uuid7(), 'report_id' => $reportId, 'moderator_id' => $moderator->id,
            'subject_type' => $type, 'subject_id' => $id, 'action' => $action, 'reason' => $reason,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Audit::log($moderator->id, "moderation.{$action}", $type, $id, $reason, $reportId ? ['report_id' => $reportId] : []);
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

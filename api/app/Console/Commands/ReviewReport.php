<?php

namespace App\Console\Commands;

use App\Models\Report;
use App\Models\User;
use App\Services\SafetyService;
use App\Support\ApiException;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

// ponytail: stand-in moderation tool; replace with the admin dashboard.
class ReviewReport extends Command
{
    protected $signature = 'reports:review
        {id? : Report to act on. Omit to list open reports}
        {action? : dismiss, suspend_pet, suspend_account, ban_account, or restore}
        {--moderator= : Email of a user with the moderator or admin role}
        {--reason= : Kept in the audit log}';

    protected $description = 'List or act on user reports';

    public function handle(SafetyService $safety): int
    {
        $id = $this->argument('id');
        if (! $id) {
            $this->table(['ID', 'Priority', 'Reason', 'Reported', 'Evidence', 'Details'], Report::whereIn('status', Report::OPEN)
                ->orderByDesc('priority')->oldest()->get()->map(fn (Report $r) => [
                    $r->id, $r->priority, $r->reason,
                    ($r->evidence['owner_name'] ?? '?').' / '.($r->evidence['pet_name'] ?? '?'),
                    wordwrap($r->evidence['message'] ?? $r->evidence['pet_bio'] ?? '', 50),
                    wordwrap($r->details ?? '', 50),
                ]));

            return self::SUCCESS;
        }

        $check = Validator::make(['action' => $this->argument('action')] + $this->options(), [
            'action' => ['required', Rule::in(SafetyService::ACTIONS)],
            'moderator' => ['required', 'email'],
            'reason' => ['required', 'string', 'max:1000'],
        ]);
        if ($check->fails()) {
            $this->error($check->errors()->first());

            return self::FAILURE;
        }
        $data = $check->validated();

        $report = Str::isUuid($id) ? Report::find($id) : null;
        $moderator = User::where('email', $data['moderator'])->first();
        if (! $report || ! $moderator) {
            $this->error($report ? 'Moderator not found.' : 'Report not found.');

            return self::FAILURE;
        }

        try {
            $safety->moderate($report, $moderator, $data['action'], $data['reason']);
        } catch (ApiException $e) {
            $this->error($e->getMessage());

            return self::FAILURE;
        }
        $this->info("Done: {$data['action']}.");

        return self::SUCCESS;
    }
}

<?php

namespace App\Console\Commands;

use App\Models\User;
use App\Models\Verification;
use App\Services\VerificationService;
use App\Support\ApiException;
use Illuminate\Console\Command;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;

// ponytail: stand-in reviewer tool; replace with the admin dashboard in the moderation phase.
class ReviewVerification extends Command
{
    protected $signature = 'verification:review
        {id? : Request to decide on. Omit to list open requests}
        {decision? : verified, rejected, or revoked}
        {--reviewer= : Email of a user with the reviewer or admin role}
        {--reason= : Shown to the owner}
        {--expires= : Date the verification lapses (Y-m-d)}';

    protected $description = 'List or decide health record verification requests';

    public function handle(VerificationService $service): int
    {
        $id = $this->argument('id');
        if (! $id) {
            $this->table(['ID', 'Record', 'Date', 'Issuer', 'Documents'], Verification::whereIn('status', Verification::OPEN)
                ->with('record.documents')->oldest()->get()->map(fn (Verification $v) => [
                    $v->id, $v->record->name, $v->record->recorded_on?->toDateString(), $v->record->issuer,
                    $v->record->documents->map(fn ($d) => Storage::disk($d->disk)->path($d->path))->implode("\n"),
                ]));

            return self::SUCCESS;
        }

        $check = Validator::make(['decision' => $this->argument('decision')] + $this->options(), [
            'decision' => ['required', 'in:verified,rejected,revoked'],
            'reviewer' => ['required', 'email'],
            'reason' => ['required', 'string', 'max:1000'],
            'expires' => ['nullable', 'date_format:Y-m-d', 'after:today'],
        ]);
        if ($check->fails()) {
            $this->error($check->errors()->first());

            return self::FAILURE;
        }
        $data = $check->validated();

        $verification = Str::isUuid($id) ? Verification::whereNotNull('health_record_id')->find($id) : null;
        $reviewer = User::where('email', $data['reviewer'])->first();
        if (! $verification || ! $reviewer) {
            $this->error($verification ? 'Reviewer not found.' : 'Request not found.');

            return self::FAILURE;
        }

        try {
            // Midday UTC falls on the same calendar date in most time zones.
            $expires = isset($data['expires']) ? Carbon::parse($data['expires'], 'UTC')->setTime(12, 0) : null;
            $service->decide($verification, $reviewer, $data['decision'], $data['reason'], $expires);
        } catch (ApiException $e) {
            $this->error($e->getMessage());

            return self::FAILURE;
        }
        $this->info("Marked {$data['decision']}.");

        return self::SUCCESS;
    }
}

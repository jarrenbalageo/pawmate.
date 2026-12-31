<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Api\Admin\AdminController as Admin;
use App\Http\Controllers\Controller;
use App\Models\HealthRecordDocument;
use App\Models\User;
use App\Models\Verification;
use App\Services\PhotoStorage;
use App\Services\VerificationService;
use App\Support\Audit;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

class VerificationController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        [$q, $status] = Admin::filters($request, ['open', 'verified', 'rejected', 'revoked', 'expired']);
        $page = $this->query()
            ->when($status === 'open', fn ($b) => $b->whereIn('status', Verification::OPEN))
            ->when($status === 'expired', fn ($b) => $b->where('status', 'verified')->where('expires_at', '<', now()))
            ->when($status === 'verified', fn ($b) => $b->where('status', 'verified')->where(fn ($b) => $b->whereNull('expires_at')->orWhere('expires_at', '>=', now())))
            ->when(in_array($status, ['rejected', 'revoked'], true), fn ($b) => $b->where('status', $status))
            ->when($q, fn ($b) => $b->where(fn ($b) => $b
                ->whereHas('record', fn ($b) => $b->where('name', 'ilike', $q)->orWhere('issuer', 'ilike', $q))
                ->orWhereHas('pet', fn ($b) => $b->where('name', 'ilike', $q))))
            ->orderBy('created_at', $status === 'open' ? 'asc' : 'desc')->orderBy('id')->paginate(20);

        return Admin::page($page, $this->row(...));
    }

    public function show(string $verification): JsonResponse
    {
        $v = $this->query()->findOrFail($verification);
        $current = $this->isCurrent($v);

        return response()->json(['data' => $this->row($v) + [
            'record_type' => $v->record->record_type,
            'recorded_on' => $v->record->recorded_on?->toDateString(),
            'issuer' => $v->record->issuer,
            'notes' => $v->record->notes,
            'scope' => $v->scope,
            'reason' => $v->decision_reason,
            'reviewer' => User::whereKey($v->reviewer_id)->value('email'),
            'decided_at' => Admin::time($v->decided_at),
            'expires_at' => Admin::time($v->expires_at),
            'current' => $current,
            'documents' => $current ? $v->record->documents->map(fn (HealthRecordDocument $d) => [
                'id' => $d->id, 'url' => "/verifications/{$v->id}/documents/{$d->id}",
            ]) : [],
            'actions' => match (true) {
                ! $current => [],
                in_array($v->status, Verification::OPEN, true) => ['verified', 'rejected'],
                $this->status($v) === 'verified' => ['revoked'],
                default => [],
            },
        ]]);
    }

    public function update(Request $request, string $verification, VerificationService $service): JsonResponse
    {
        $data = $request->validate([
            'action' => ['required', Rule::in(['verified', 'rejected', 'revoked'])],
            'reason' => ['required', 'string', 'max:1000'],
            'expires' => ['nullable', 'date_format:Y-m-d', 'after:today'],
        ]);
        // Midday UTC falls on the same calendar date in most time zones.
        $expires = isset($data['expires']) ? Carbon::parse($data['expires'], 'UTC')->setTime(12, 0) : null;
        $service->decide($this->query()->findOrFail($verification), $request->user(), $data['action'], $data['reason'], $expires);

        return $this->show($verification);
    }

    public function document(Request $request, string $verification, string $document, PhotoStorage $storage): StreamedResponse
    {
        $v = $this->query()->findOrFail($verification);
        abort_unless($this->isCurrent($v), 404);
        $document = $v->record->documents()->findOrFail($document);
        Audit::log($request->user()->id, 'verification.document_viewed', 'health_record', $v->health_record_id, null, [
            'verification_id' => $v->id, 'document_id' => $document->id,
        ]);

        return $storage->response($document->path, 'private, no-store');
    }

    private function query(): Builder
    {
        return Verification::whereNotNull('health_record_id')->with(['record', 'pet.owner.ownerProfile']);
    }

    /** Reviewers see documents only for the latest request, while the owner consents. */
    private function isCurrent(Verification $v): bool
    {
        return $v->record->verification_status !== 'not_submitted'
            && $v->record->verifications()->value('id') === $v->id
            && $v->pet->owner->hasConsent('health_records');
    }

    private function status(Verification $v): string
    {
        return $v->status === 'verified' && $v->expires_at?->isPast() ? 'expired' : $v->status;
    }

    private function row(Verification $v): array
    {
        return [
            'id' => $v->id, 'record' => $v->record->name, 'pet_name' => $v->pet->name,
            'owner' => $v->pet->owner->ownerProfile?->display_name, 'status' => $this->status($v),
            'created_at' => Admin::time($v->created_at),
        ];
    }
}

<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Api\Admin\AdminController as Admin;
use App\Http\Controllers\Controller;
use App\Models\Pet;
use App\Models\PetPhoto;
use App\Models\Report;
use App\Models\User;
use App\Services\PhotoStorage;
use App\Services\SafetyService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ModerationController extends Controller
{
    public function __construct(private readonly SafetyService $safety) {}

    public function reports(Request $request): JsonResponse
    {
        [$q, $status] = Admin::filters($request, ['open', 'urgent', 'resolved', 'dismissed']);
        $page = Report::query()
            ->when($status === 'open' || $status === 'urgent', fn ($b) => $b->whereIn('status', Report::OPEN))
            ->when($status === 'urgent', fn ($b) => $b->where('priority', 'urgent'))
            ->when(in_array($status, ['resolved', 'dismissed'], true), fn ($b) => $b->where('status', $status))
            ->when($q, fn ($b) => $b->where(fn ($b) => $b->where('reason', 'ilike', $q)->orWhere('details', 'ilike', $q)
                ->orWhereRaw("evidence->>'owner_name' ilike ?", [$q])->orWhereRaw("evidence->>'pet_name' ilike ?", [$q])))
            ->orderByRaw("CASE WHEN status IN ('open','in_review','escalated') THEN 0 ELSE 1 END")
            ->orderByDesc('priority')->latest()->orderByDesc('id')->paginate(20);

        return Admin::page($page, $this->report(...));
    }

    public function showReport(string $report): JsonResponse
    {
        $report = Report::findOrFail($report);
        $ownerId = $report->evidence['owner_id'] ?? null;
        $owner = User::with('ownerProfile')->find($ownerId);
        $pet = Pet::find($report->evidence['pet_id'] ?? null);

        return response()->json(['data' => $this->report($report) + [
            'details' => $report->details,
            'evidence' => (object) $report->evidence,
            'reporter' => User::whereKey($report->reporter_id)->value('email'),
            'account' => $owner ? $this->account($owner) : null,
            'pet' => $pet ? $this->pet($pet) : null,
            'related' => Report::where('evidence->owner_id', $ownerId)->whereKeyNot($report->id)->latest()->limit(10)->get()->map($this->report(...)),
            'history' => $this->history('report_id', $report->id),
            'actions' => $this->safety->reportActions($report),
        ]]);
    }

    public function updateReport(Request $request, string $report): JsonResponse
    {
        $data = $this->decision($request, SafetyService::ACTIONS);
        $this->safety->moderate(Report::findOrFail($report), $request->user(), $data['action'], $data['reason']);

        return $this->showReport($report);
    }

    public function accounts(Request $request): JsonResponse
    {
        [$q, $status] = Admin::filters($request, ['active', 'suspended', 'banned']);
        $page = User::with('ownerProfile')
            ->when($status, fn ($b) => $b->where('status', $status))
            ->when($q, fn ($b) => $b->where(fn ($b) => $b->where('email', 'ilike', $q)
                ->orWhereHas('ownerProfile', fn ($b) => $b->where('display_name', 'ilike', $q))))
            ->latest()->orderByDesc('id')->paginate(20);

        return Admin::page($page, $this->account(...));
    }

    public function showAccount(string $account): JsonResponse
    {
        $user = User::with(['ownerProfile', 'pets'])->findOrFail($account);

        return response()->json(['data' => $this->account($user) + [
            'city' => $user->ownerProfile?->city_or_service_area,
            'pets' => $user->pets->map($this->pet(...)),
            'related' => Report::where('evidence->owner_id', $user->id)->latest()->limit(10)->get()->map($this->report(...)),
            'history' => $this->history('subject_id', $user->id),
            'actions' => SafetyService::accountActions($user),
        ]]);
    }

    public function updateAccount(Request $request, string $account): JsonResponse
    {
        $this->act($request, User::findOrFail($account), ['suspend_account', 'ban_account', 'restore']);

        return $this->showAccount($account);
    }

    public function pets(Request $request): JsonResponse
    {
        [$q, $status] = Admin::filters($request, ['draft', 'active', 'paused', 'suspended']);
        $page = Pet::with('owner.ownerProfile')
            ->when($status, fn ($b) => $b->where('profile_status', $status))
            ->when($q, fn ($b) => $b->where(fn ($b) => $b->where('name', 'ilike', $q)->orWhere('city_or_service_area', 'ilike', $q)
                ->orWhereHas('owner', fn ($b) => $b->where('email', 'ilike', $q))))
            ->latest()->orderByDesc('id')->paginate(20);

        return Admin::page($page, fn (Pet $p) => $this->pet($p) + ['owner' => $this->ownerName($p->owner)]);
    }

    public function showPet(string $pet): JsonResponse
    {
        $pet = Pet::with(['owner.ownerProfile', 'species', 'breed', 'photos', 'modes'])->findOrFail($pet);

        return response()->json(['data' => $this->pet($pet) + [
            'account' => $this->account($pet->owner),
            'species' => $pet->species?->name,
            'breed' => $pet->breed?->name ?? $pet->breed_name,
            'sex' => $pet->sex,
            'bio' => $pet->bio,
            'modes' => $pet->modes->where('is_active', true)->pluck('mode')->values(),
            'photos' => $pet->photos->map($this->photo(...)),
            'related' => Report::where('evidence->pet_id', $pet->id)->latest()->limit(10)->get()->map($this->report(...)),
            'history' => $this->history('subject_id', $pet->id),
            'actions' => SafetyService::petActions($pet),
        ]]);
    }

    public function updatePet(Request $request, string $pet): JsonResponse
    {
        $this->act($request, Pet::findOrFail($pet), ['suspend_pet', 'restore']);

        return $this->showPet($pet);
    }

    public function photos(Request $request): JsonResponse
    {
        [$q, $status] = Admin::filters($request, ['pending', 'approved', 'rejected']);
        $page = PetPhoto::with('pet.owner.ownerProfile')
            ->when($status, fn ($b) => $b->where('moderation_status', $status))
            ->when($q, fn ($b) => $b->whereHas('pet', fn ($b) => $b->where('name', 'ilike', $q)))
            ->orderBy('created_at', $status === 'pending' ? 'asc' : 'desc')->orderBy('id')->paginate(20);

        return Admin::page($page, fn (PetPhoto $p) => $this->photo($p) + [
            'pet' => $this->pet($p->pet), 'owner' => $this->ownerName($p->pet->owner),
        ]);
    }

    public function updatePhoto(Request $request, string $photo): JsonResponse
    {
        $photo = PetPhoto::findOrFail($photo);
        $this->act($request, $photo, ['approve_photo', 'reject_photo']);

        return response()->json(['data' => $this->photo($photo->fresh())]);
    }

    public function photoFile(Request $request, string $photo, PhotoStorage $storage): StreamedResponse
    {
        $photo = PetPhoto::findOrFail($photo);

        return $storage->response($request->query('size') === 'thumb' ? ($photo->thumbnail_path ?? $photo->path) : $photo->path, 'private, max-age=300');
    }

    private function decision(Request $request, array $actions): array
    {
        return $request->validate(['action' => ['required', Rule::in($actions)], 'reason' => ['required', 'string', 'max:1000']]);
    }

    private function act(Request $request, User|Pet|PetPhoto $subject, array $actions): void
    {
        $data = $this->decision($request, $actions);
        $this->safety->act($request->user(), $subject, $data['action'], $data['reason']);
    }

    private function report(Report $r): array
    {
        return [
            'id' => $r->id, 'subject_type' => $r->subject_type, 'reason' => $r->reason,
            'priority' => $r->priority, 'status' => $r->status,
            'owner_name' => $r->evidence['owner_name'] ?? null, 'pet_name' => $r->evidence['pet_name'] ?? null,
            'created_at' => Admin::time($r->created_at),
        ];
    }

    private function account(User $u): array
    {
        return [
            'id' => $u->id, 'email' => $u->email, 'name' => $u->ownerProfile?->display_name,
            'role' => $u->role, 'status' => $u->status, 'created_at' => Admin::time($u->created_at),
        ];
    }

    private function pet(Pet $p): array
    {
        return ['id' => $p->id, 'name' => $p->name, 'city' => $p->city_or_service_area, 'status' => $p->profile_status, 'created_at' => Admin::time($p->created_at)];
    }

    private function photo(PetPhoto $p): array
    {
        return [
            'id' => $p->id, 'status' => $p->moderation_status, 'url' => "/photos/{$p->id}/file",
            'created_at' => Admin::time($p->created_at), 'actions' => SafetyService::photoActions($p),
        ];
    }

    private function ownerName(User $u): string
    {
        return $u->ownerProfile?->display_name ?? $u->email;
    }

    private function history(string $column, string $id): array
    {
        return DB::table('moderation_actions as m')->leftJoin('users', 'users.id', '=', 'm.moderator_id')
            ->where("m.{$column}", $id)->orderByDesc('m.id')->limit(20)
            ->get(['m.id', 'm.action', 'm.reason', 'm.created_at', 'users.email as moderator'])
            ->map(fn ($m) => ['created_at' => Admin::time($m->created_at)] + (array) $m)->all();
    }
}

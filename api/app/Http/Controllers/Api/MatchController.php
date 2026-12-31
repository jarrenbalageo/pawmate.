<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\CandidateResource;
use App\Models\Pet;
use App\Models\PetMatch;
use App\Services\DiscoveryService;
use App\Services\MatchingService;
use App\Support\ApiException;
use App\Support\PetOptions;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class MatchController extends Controller
{
    public function __construct(private readonly DiscoveryService $discovery) {}

    public function swipe(Request $request, MatchingService $matching): JsonResponse
    {
        $data = $request->validate([
            'pet_id' => ['required', 'uuid'],
            'target_pet_id' => ['required', 'uuid', 'different:pet_id'],
            'mode' => ['required', Rule::in(PetOptions::MODES)],
            'action' => ['required', Rule::in(['like', 'pass'])],
        ]);
        $mode = $data['mode'];
        $target = strtolower($data['target_pet_id']);

        $own = PetController::owned($request, $data['pet_id']);
        if ($own->profile_status !== 'active' || ! $own->modes()->where(['mode' => $mode, 'is_active' => true])->exists()) {
            throw new ApiException(409, 'pet_not_discoverable', 'Activate this pet and turn on this mode to start discovering.');
        }
        $pair = $this->discovery->pair($own, $target, $mode)
            ?? throw new ApiException(404, 'candidate_unavailable', 'This pet is no longer available.');

        $match = $matching->swipe($own, $target, $mode, $data['action']);

        return response()->json(['data' => [
            'action' => $data['action'],
            'match' => $match ? $this->present($match, $own, $pair) : null,
        ]]);
    }

    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'mode' => ['sometimes', Rule::in(PetOptions::MODES)],
            'page' => ['sometimes', 'integer', 'between:1,1000'],
        ]);
        $userId = $request->user()->id;
        $visible = fn () => $this->discovery->visibleTo($userId)->select('pets.id');
        $mine = fn () => $request->user()->pets()->select('id');
        $modeOn = fn (string $column) => fn ($q) => $q->from('pet_modes')
            ->whereColumn('pet_modes.pet_id', "matches.{$column}")
            ->whereColumn('pet_modes.mode', 'matches.mode')
            ->where('pet_modes.is_active', true);

        // ponytail: evaluates each match on the page separately; batch it if match lists get slow.
        $page = $this->active($userId)
            ->when($data['mode'] ?? null, fn ($q, $mode) => $q->where('mode', $mode))
            ->where(fn ($q) => $q
                ->where(fn ($q) => $q->whereIn('pet_a_id', $mine())->whereIn('pet_b_id', $visible()))
                ->orWhere(fn ($q) => $q->whereIn('pet_b_id', $mine())->whereIn('pet_a_id', $visible())))
            ->whereExists($modeOn('pet_a_id'))->whereExists($modeOn('pet_b_id'))
            ->latest()->orderByDesc('id')
            ->paginate(config('pawmate.discovery.per_page'));

        $items = $page->getCollection()->map(fn (PetMatch $m) => $this->resolve($m, $userId))->filter()->values();

        return response()->json(['data' => $items] + $page->toArray());
    }

    public function show(Request $request, string $match): JsonResponse
    {
        $userId = $request->user()->id;
        $data = $this->resolve($this->active($userId)->findOrFail($match), $userId);
        abort_unless($data, 404);

        return response()->json(['data' => $data]);
    }

    public function unmatch(Request $request, string $match): Response
    {
        $userId = $request->user()->id;
        $match = PetMatch::involving($userId)->findOrFail($match);
        PetMatch::whereKey($match->id)->whereNull('ended_at')
            ->update(['ended_at' => now(), 'ended_by' => $userId, 'end_reason' => 'unmatched']);

        return response()->noContent();
    }

    private function active(string $userId): Builder
    {
        return PetMatch::involving($userId)->whereNull('ended_at')->with(['petA', 'petB']);
    }

    private function resolve(PetMatch $match, string $userId): ?array
    {
        [$own, $other] = $match->sides($userId);
        $pair = $this->discovery->pair($own, $other->id, $match->mode);

        return $pair ? $this->present($match, $own, $pair) : null;
    }

    private function present(PetMatch $match, Pet $own, array $pair): array
    {
        return [
            'id' => $match->id,
            'mode' => $match->mode,
            'matched_at' => $match->created_at->toIso8601String(),
            'pet' => ['id' => $own->id, 'name' => $own->name],
            'candidate' => CandidateResource::make($pair['pet'], $pair['km'], $pair['compatibility']),
        ];
    }
}

<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\PetMatch;
use App\Services\DiscoveryService;
use App\Services\MatchingService;
use App\Support\ApiException;
use App\Support\PetOptions;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class MatchController extends Controller
{
    public function __construct(private readonly MatchingService $matching) {}

    public function swipe(Request $request, DiscoveryService $discovery): JsonResponse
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
        $pair = $discovery->pair($own, $target, $mode)
            ?? throw new ApiException(404, 'candidate_unavailable', 'This pet is no longer available.');

        $match = $this->matching->swipe($own, $target, $mode, $data['action']);

        return response()->json(['data' => [
            'action' => $data['action'],
            'match' => $match ? $this->matching->present($match, $own, $pair) : null,
        ]]);
    }

    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'mode' => ['sometimes', Rule::in(PetOptions::MODES)],
            'page' => ['sometimes', 'integer', 'between:1,1000'],
        ]);
        $userId = $request->user()->id;

        // ponytail: evaluates each match on the page separately; batch it if match lists get slow.
        $page = $this->matching->visible($userId)
            ->when($data['mode'] ?? null, fn ($q, $mode) => $q->where('mode', $mode))
            ->latest()->orderByDesc('id')
            ->paginate(config('pawmate.discovery.per_page'));

        $items = $page->getCollection()->map(fn (PetMatch $m) => $this->matching->resolve($m, $userId))->filter()->values();

        return response()->json(['data' => $items] + $page->toArray());
    }

    public function show(Request $request, string $match): JsonResponse
    {
        return response()->json(['data' => $this->matching->find($match, $request->user()->id)[1]]);
    }

    public function unmatch(Request $request, string $match): Response
    {
        $userId = $request->user()->id;
        $match = PetMatch::involving($userId)->findOrFail($match);
        PetMatch::whereKey($match->id)->whereNull('ended_at')
            ->update(['ended_at' => now(), 'ended_by' => $userId, 'end_reason' => 'unmatched']);

        return response()->noContent();
    }
}

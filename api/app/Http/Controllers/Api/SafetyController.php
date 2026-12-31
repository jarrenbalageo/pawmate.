<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Block;
use App\Models\Report;
use App\Services\SafetyService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class SafetyController extends Controller
{
    public function __construct(private readonly SafetyService $safety) {}

    public function report(Request $request): JsonResponse
    {
        $data = $request->validate([
            'subject_type' => ['required', Rule::in(['pet', 'match', 'message'])],
            'subject_id' => ['required', 'uuid'],
            'reason' => ['required', Rule::in(Report::REASONS)],
            'details' => ['nullable', 'string', 'max:1000'],
            'block' => ['sometimes', 'boolean'],
        ]);
        $report = $this->safety->report($request->user()->id, $data);

        return response()->json(['data' => ['id' => $report->id, 'status' => $report->status]], $report->wasRecentlyCreated ? 201 : 200);
    }

    public function blocks(Request $request): JsonResponse
    {
        $request->validate(['page' => ['sometimes', 'integer', 'between:1,1000']]);
        $page = Block::where('blocker_id', $request->user()->id)->with('blocked.ownerProfile')
            ->latest()->orderByDesc('id')->paginate(config('pawmate.discovery.per_page'));

        return response()->json(['data' => $page->getCollection()->map(fn (Block $b) => $this->present($b))] + $page->toArray());
    }

    public function block(Request $request): JsonResponse
    {
        $data = $request->validate([
            'subject_type' => ['required', Rule::in(['pet', 'match'])],
            'subject_id' => ['required', 'uuid'],
        ]);
        $userId = $request->user()->id;
        [$pet] = $this->safety->subject($userId, $data['subject_type'], $data['subject_id']);
        $block = $this->safety->block($userId, $pet->owner_id);

        return response()->json(['data' => $this->present($block)], $block->wasRecentlyCreated ? 201 : 200);
    }

    public function unblock(Request $request, string $block): Response
    {
        Block::where('blocker_id', $request->user()->id)->findOrFail($block)->delete();

        return response()->noContent();
    }

    private function present(Block $block): array
    {
        return [
            'id' => $block->id,
            'display_name' => $block->blocked->ownerProfile?->display_name,
            'blocked_at' => $block->created_at->toIso8601String(),
        ];
    }
}

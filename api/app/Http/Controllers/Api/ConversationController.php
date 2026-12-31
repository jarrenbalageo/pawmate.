<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\Pet;
use App\Models\PetMatch;
use App\Models\User;
use App\Notifications\MatchActivity;
use App\Services\MatchingService;
use App\Support\ApiException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;

/** Conversations are addressed by match id and created with the first message. */
class ConversationController extends Controller
{
    private const PAGE = 30;

    public function __construct(private readonly MatchingService $matching) {}

    public function index(Request $request): JsonResponse
    {
        $request->validate(['page' => ['sometimes', 'integer', 'between:1,1000']]);
        $userId = $request->user()->id;

        $page = $this->matching->visible($userId)
            ->select('matches.*')
            ->leftJoin('conversations', 'conversations.match_id', '=', 'matches.id')
            ->orderByRaw('coalesce(conversations.last_message_at, matches.created_at) desc')
            ->orderByDesc('matches.id')
            ->paginate(config('pawmate.discovery.per_page'));

        $conversations = Conversation::whereIn('match_id', $page->getCollection()->pluck('id'))
            ->withCount(['messages as unread' => fn ($q) => $q->where('sender_id', '!=', $userId)->whereNull('read_at')])
            ->get()->keyBy('match_id');

        // latestOfMany() needs max(uuid), which PostgreSQL lacks.
        $last = Message::whereIn('conversation_id', $conversations->pluck('id'))
            ->selectRaw('distinct on (conversation_id) *')
            ->orderBy('conversation_id')->orderByDesc('created_at')->orderByDesc('id')
            ->get()->keyBy('conversation_id');

        $items = $page->getCollection()->map(function (PetMatch $m) use ($userId, $conversations, $last) {
            $data = $this->matching->resolve($m, $userId);
            $c = $conversations->get($m->id);

            return $data ? $data + [
                'last_message' => $c ? $last->get($c->id)?->toApi($userId) : null,
                'unread' => $c?->unread ?? 0,
            ] : null;
        })->filter()->values();

        return response()->json(['data' => $items] + $page->toArray());
    }

    public function messages(Request $request, string $match): JsonResponse
    {
        $data = $request->validate(['before' => ['sometimes', 'uuid']]);
        $userId = $request->user()->id;
        [$match] = $this->matching->find($match, $userId);

        $query = Message::whereIn('conversation_id', Conversation::where('match_id', $match->id)->select('id'));
        if (isset($data['before'])) {
            $cursor = (clone $query)->findOrFail($data['before']);
            $query->whereRaw('(created_at, id) < (select created_at, id from messages where id = ?)', [$cursor->id]);
        }
        $messages = $query->orderByDesc('created_at')->orderByDesc('id')->limit(self::PAGE + 1)->get();

        return response()->json([
            'data' => $messages->take(self::PAGE)->map->toApi($userId)->values(),
            'has_more' => $messages->count() > self::PAGE,
        ]);
    }

    public function send(Request $request, string $match): JsonResponse
    {
        $data = $request->validate([
            'body' => ['required', 'string', 'max:2000'],
            'client_id' => ['required', 'uuid'],
        ]);
        $userId = $request->user()->id;
        [$match] = $this->matching->find($match, $userId);
        [$own, $other] = $match->sides($userId);

        [$message, $conversation] = DB::transaction(function () use ($match, $userId, $data) {
            // Serializes sends per match, which also makes retries idempotent.
            $locked = PetMatch::whereKey($match->id)->lockForUpdate()->first();
            abort_if($locked->ended_at, 404);
            $conversation = Conversation::firstOrCreate(['match_id' => $match->id]);

            $existing = Message::where(['sender_id' => $userId, 'client_id' => $data['client_id']])->first();
            if ($existing) {
                if ($existing->conversation_id !== $conversation->id) {
                    throw new ApiException(409, 'duplicate_client_id', 'That message id was already used.');
                }

                return [$existing, $conversation];
            }

            return [$this->store($conversation, $userId, $data['body'], $data['client_id']), $conversation];
        });

        if ($message->wasRecentlyCreated) {
            $this->notify($other, $own, $match, $conversation);
            $this->demoReply($other, $own, $match, $conversation);
        }

        return response()->json(['data' => $message->toApi($userId)], $message->wasRecentlyCreated ? 201 : 200);
    }

    public function read(Request $request, string $match): Response
    {
        $user = $request->user();
        [$match] = $this->matching->find($match, $user->id);

        Message::whereIn('conversation_id', Conversation::where('match_id', $match->id)->select('id'))
            ->where('sender_id', '!=', $user->id)->whereNull('read_at')->update(['read_at' => now()]);
        $user->unreadNotifications()->whereRaw("data::json->>'match_id' = ?", [$match->id])->update(['read_at' => now()]);

        return response()->noContent();
    }

    private function store(Conversation $conversation, string $senderId, string $body, ?string $clientId = null): Message
    {
        $message = $conversation->messages()->create(['sender_id' => $senderId, 'body' => $body, 'client_id' => $clientId]);
        $conversation->forceFill(['last_message_at' => now()])->save();

        return $message;
    }

    /** One alert per unread burst. */
    private function notify(Pet $recipient, Pet $sender, PetMatch $match, Conversation $conversation): void
    {
        $unread = $conversation->messages()->where('sender_id', $sender->owner_id)->whereNull('read_at')->count();
        if ($unread === 1) {
            $recipient->owner->notify(new MatchActivity('new_message', $match->id, $sender->name));
        }
    }

    private function demoReply(Pet $demo, Pet $real, PetMatch $match, Conversation $conversation): void
    {
        $isDemo = fn (User $u) => str_ends_with($u->email, '@example.com');
        if (! app()->environment('local') || ! $isDemo($demo->owner) || $isDemo($real->owner)
            || $conversation->messages()->where('sender_id', $demo->owner_id)->exists()) {
            return;
        }

        $conversation->messages()->whereNull('read_at')->update(['read_at' => now()]);
        $this->store($conversation, $demo->owner_id, "Hi! Thanks for reaching out about {$demo->name}. (This is an automatic demo reply.)");
        $this->notify($real, $demo, $match, $conversation);
    }
}

import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../matches/domain/pet_match.dart';
import '../domain/messaging.dart';
import 'inbox_cubit.dart';

part 'chat_cubit.freezed.dart';

@freezed
abstract class ChatState with _$ChatState {
  const factory ChatState({
    PetMatch? match,

    /// Newest first, with unconfirmed messages ahead of confirmed ones.
    @Default([]) List<ChatMessage> messages,
    @Default(false) bool hasMore,
    @Default(false) bool loadingOlder,
    @Default(false) bool closed,
    @Default(false) bool offline,
    Failure? loadFailure,
    Failure? actionFailure,
  }) = _ChatState;
}

bool _gone(Failure f) => f is ValidationFailure && f.code == 'not_found';

String _uuid() {
  final random = Random.secure();
  final b = List.generate(16, (_) => random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this.matchId, this._repository, this._matches, this._inbox)
    : super(const ChatState());

  static const pollInterval = Duration(seconds: 4);

  final String matchId;
  final MessagingRepository _repository;
  final MatchRepository _matches;
  final InboxCubit _inbox;
  Timer? _timer;
  var _polling = false;
  var _paused = false;
  final _confirmedDuringPoll = <String>{};

  Future<void> load() async {
    _inbox.chatOpened(matchId);
    emit(state.copyWith(loadFailure: null));
    final (match, page) = await (
      _matches.get(matchId),
      _repository.messages(matchId),
    ).wait;
    if (isClosed) return;
    switch ((match, page)) {
      case (Ok(value: final m), Ok(value: final p)):
        emit(
          state.copyWith(match: m, messages: p.messages, hasMore: p.hasMore),
        );
        _inbox.markRead(matchId);
        _startPolling();
      case (Err(:final failure), _) || (_, Err(:final failure)):
        _gone(failure) ? _end() : emit(state.copyWith(loadFailure: failure));
    }
  }

  void _startPolling() {
    _timer?.cancel();
    if (_paused || state.closed || state.match == null) return;
    _timer = Timer.periodic(pollInterval, (_) => refresh());
  }

  void setPaused(bool paused) {
    _paused = paused;
    _startPolling();
    if (!paused) refresh();
  }

  void _end() {
    _timer?.cancel();
    _inbox.removed(matchId);
    emit(state.copyWith(closed: true));
  }

  Future<void> refresh() async {
    if (_polling || state.match == null || state.closed) return;
    _polling = true;
    _confirmedDuringPoll.clear();
    final result = await _repository.messages(matchId);
    _polling = false;
    if (isClosed || state.closed) return;
    switch (result) {
      case Err(:final failure) when _gone(failure):
        _end();
      case Err(:final failure):
        emit(state.copyWith(offline: failure is NetworkFailure));
      case Ok(:final value):
        _merge(value);
    }
  }

  void _merge(MessagePage page) {
    final latest = page.messages;
    final ids = {for (final m in latest) m.id};
    final clientIds = {for (final m in latest) ?m.clientId};
    final pending = state.messages.where(
      (m) => m.pending && !clientIds.contains(m.clientId),
    );
    final known = state.messages.where((m) => !m.pending).toList();
    final ahead = known.where(
      (m) => _confirmedDuringPoll.contains(m.id) && !ids.contains(m.id),
    );
    final rest = known
        .where((m) => !_confirmedDuringPoll.contains(m.id))
        .toList();
    // Without overlap, more than a page arrived; start over from the newest.
    final gap = page.hasMore && !rest.any((m) => ids.contains(m.id));
    final older = gap || !page.hasMore
        ? const <ChatMessage>[]
        : rest
              .skipWhile((m) => !ids.contains(m.id))
              .where((m) => !ids.contains(m.id));
    emit(
      state.copyWith(
        offline: false,
        messages: [...pending, ...ahead, ...latest, ...older],
        hasMore: older.isEmpty ? page.hasMore : state.hasMore,
      ),
    );
    if (!_paused &&
        latest.any((m) => !m.mine && m.status != MessageStatus.read)) {
      _inbox.markRead(matchId);
    }
  }

  Future<void> loadOlder() async {
    final oldest = state.messages.where((m) => !m.pending).lastOrNull;
    if (!state.hasMore || state.loadingOlder || oldest == null) return;
    emit(state.copyWith(loadingOlder: true));
    final result = await _repository.messages(matchId, before: oldest.id);
    if (isClosed) return;
    switch (result) {
      case Err(:final failure) when _gone(failure):
        _end();
      case Err(:final failure):
        emit(state.copyWith(loadingOlder: false, actionFailure: failure));
      case Ok(:final value):
        final stillThere = state.messages.lastOrNull?.id == oldest.id;
        emit(
          stillThere
              ? state.copyWith(
                  loadingOlder: false,
                  messages: [...state.messages, ...value.messages],
                  hasMore: value.hasMore,
                )
              : state.copyWith(loadingOlder: false),
        );
    }
  }

  void send(String text) {
    final body = text.trim();
    if (body.isEmpty || state.closed) return;
    final id = _uuid();
    final message = ChatMessage(
      id: id,
      clientId: id,
      body: body,
      mine: true,
      sentAt: DateTime.now(),
      status: MessageStatus.sending,
    );
    emit(state.copyWith(messages: [message, ...state.messages]));
    _deliver(message);
  }

  void retry(ChatMessage message) {
    final again = message.copyWith(status: MessageStatus.sending);
    _replace(again);
    _deliver(again);
  }

  void discard(ChatMessage message) =>
      emit(state.copyWith(messages: [...state.messages]..remove(message)));

  void clearActionFailure() => emit(state.copyWith(actionFailure: null));

  void _replace(ChatMessage message) => emit(
    state.copyWith(
      messages: [
        for (final m in state.messages)
          m.pending && m.clientId == message.clientId ? message : m,
      ],
    ),
  );

  Future<void> _deliver(ChatMessage message) async {
    final result = await _repository.send(
      matchId,
      message.body,
      message.clientId!,
    );
    if (isClosed) return;
    final others = state.messages
        .where((m) => !(m.pending && m.clientId == message.clientId))
        .toList();
    switch (result) {
      case Ok(:final value):
        _confirmedDuringPoll.add(value.id);
        final exists = others.any((m) => m.id == value.id);
        emit(
          state.copyWith(
            offline: false,
            messages: exists
                ? others
                : [
                    ...others.where((m) => m.pending),
                    value,
                    ...others.where((m) => !m.pending),
                  ],
          ),
        );
      case Err(:final failure) when _gone(failure):
        _end();
      case Err(:final failure):
        _replace(message.copyWith(status: MessageStatus.failed));
        if (failure is! NetworkFailure) {
          emit(state.copyWith(actionFailure: failure));
        }
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _inbox.chatClosed(matchId);
    return super.close();
  }
}

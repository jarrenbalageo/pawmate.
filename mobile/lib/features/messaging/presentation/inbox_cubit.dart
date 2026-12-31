import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../domain/messaging.dart';

part 'inbox_cubit.freezed.dart';

@freezed
abstract class InboxState with _$InboxState {
  const InboxState._();
  const factory InboxState({
    List<Conversation>? conversations,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(false) bool busy,
    Failure? loadFailure,
    Failure? actionFailure,
    @Default({}) Map<String, int> unread,
    ActivityAlert? alert,

    /// A tapped push notification waiting for navigation.
    AlertTarget? opened,
  }) = _InboxState;

  int get totalUnread => unread.values.fold(0, (a, b) => a + b);
}

/// App-wide unread counts, alerts, and the conversation list.
class InboxCubit extends Cubit<InboxState> {
  InboxCubit(this._repository, this._push) : super(const InboxState());

  // ponytail: polling keeps chat simple; move to WebSockets when traffic grows.
  static const pollInterval = Duration(seconds: 8);

  final MessagingRepository _repository;
  final PushService _push;
  Timer? _timer;
  var _subscriptions = <StreamSubscription<Object?>>[];
  final _seen = <String>{};
  String? _openChat;
  var _active = false;
  var _polling = false;
  var _session = 0;
  var _listGeneration = 0;

  bool _stale(int session) => isClosed || session != _session;

  void start() {
    if (_active) return;
    _active = true;
    _subscriptions = [
      _push.tokens.listen((t) => _repository.registerDevice(t, _push.platform)),
      _push.received.listen((_) => refresh()),
      _push.opened.listen((t) => emit(state.copyWith(opened: t))),
    ];
    _push.start();
    resume();
  }

  void resume() {
    if (!_active) return;
    _timer?.cancel();
    _timer = Timer.periodic(pollInterval, (_) => refresh());
    refresh();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  void reset() {
    _active = false;
    _polling = false;
    _session++;
    _listGeneration++;
    _stop();
    _seen.clear();
    _openChat = null;
    emit(const InboxState());
  }

  void _stop() {
    pause();
    for (final s in _subscriptions) {
      s.cancel();
    }
    _subscriptions = [];
    _push.stop();
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }

  Future<void> refresh() async {
    if (_polling) return;
    _polling = true;
    final session = _session;
    final result = await _repository.activity();
    if (_stale(session)) return;
    _polling = false;
    // Background failures are retried on the next tick.
    if (result case Ok(:final value)) {
      final unread = {...value.unread}..remove(_openChat);
      final fresh = value.alerts.where((a) => _seen.add(a.id)).toList();
      final changed = fresh.isNotEmpty || !mapEquals(unread, state.unread);
      final shown = fresh.where((a) => a.target.id != _openChat).firstOrNull;
      emit(state.copyWith(unread: unread, alert: shown ?? state.alert));
      if (value.alerts.isNotEmpty) {
        _repository.dismissAlerts([for (final a in value.alerts) a.id]);
      }
      if (changed && state.conversations != null) load(quiet: true);
    }
  }

  void dismissAlert() => emit(state.copyWith(alert: null));
  void clearOpened() => emit(state.copyWith(opened: null));
  void clearActionFailure() => emit(state.copyWith(actionFailure: null));

  void chatOpened(String matchId) {
    _openChat = matchId;
    if (state.alert?.target.id == matchId) dismissAlert();
  }

  void chatClosed(String matchId) {
    if (_openChat == matchId) _openChat = null;
    if (_active && !isClosed && state.conversations != null) {
      load(quiet: true);
    }
  }

  Future<void> markRead(String matchId) async {
    emit(state.copyWith(unread: {...state.unread}..remove(matchId)));
    await _repository.markRead(matchId);
  }

  void removed(String matchId) {
    _listGeneration++;
    emit(
      state.copyWith(
        busy: false,
        unread: {...state.unread}..remove(matchId),
        conversations: state.conversations
            ?.where((c) => c.match.id != matchId)
            .toList(),
      ),
    );
  }

  Future<void> load({bool quiet = false}) async {
    final generation = ++_listGeneration;
    emit(state.copyWith(loadFailure: null, busy: false));
    final result = await _repository.conversations(1);
    if (isClosed || generation != _listGeneration) return;
    switch (result) {
      case Ok(:final value):
        // A background refresh keeps pages the user already loaded.
        final keep = quiet && state.page > 1 && value.hasMore;
        final ids = {for (final c in value.conversations) c.match.id};
        emit(
          state.copyWith(
            conversations: [
              ...value.conversations,
              if (keep)
                ...?state.conversations?.where(
                  (c) => !ids.contains(c.match.id),
                ),
            ],
            page: keep ? state.page : 1,
            hasMore: keep ? state.hasMore : value.hasMore,
          ),
        );
      case Err(:final failure) when state.conversations == null:
        emit(state.copyWith(loadFailure: failure));
      case Err(:final failure):
        if (!quiet) emit(state.copyWith(actionFailure: failure));
    }
  }

  Future<void> loadMore() async {
    if (state.busy || !state.hasMore) return;
    final generation = _listGeneration;
    final next = state.page + 1;
    emit(state.copyWith(busy: true));
    final result = await _repository.conversations(next);
    if (isClosed || generation != _listGeneration) return;
    final current = state.conversations!;
    final ids = {for (final c in current) c.match.id};
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        busy: false,
        page: next,
        hasMore: value.hasMore,
        conversations: [
          ...current,
          ...value.conversations.where((c) => !ids.contains(c.match.id)),
        ],
      ),
      Err(:final failure) => state.copyWith(
        busy: false,
        actionFailure: failure,
      ),
    });
  }
}

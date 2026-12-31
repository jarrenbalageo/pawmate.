import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../domain/safety.dart';

part 'safety_cubit.freezed.dart';

@freezed
abstract class SafetyState with _$SafetyState {
  const factory SafetyState({
    List<BlockedAccount>? accounts,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(false) bool busy,
    Failure? loadFailure,

    /// Goes up whenever a block changes who is visible.
    @Default(0) int revision,
  }) = _SafetyState;
}

/// Actions return the failure, if any.
class SafetyCubit extends Cubit<SafetyState> {
  SafetyCubit(this._repository) : super(const SafetyState());
  final SafetyRepository _repository;
  int _session = 0;
  final _changes = StreamController<void>.broadcast();

  Stream<void> get blocksChanged => _changes.stream;

  @override
  Future<void> close() {
    _changes.close();
    return super.close();
  }

  void reset() {
    _session++;
    emit(const SafetyState());
  }

  Future<Failure?> _act(
    Future<Result<void>> call, {
    bool changesVisibility = true,
  }) async {
    final session = _session;
    final result = await call;
    if (result is Ok && changesVisibility && !isClosed && session == _session) {
      emit(state.copyWith(revision: state.revision + 1));
      _changes.add(null);
    }
    return result.fold((f) => f, (_) => null);
  }

  Future<Failure?> report(ReportDraft draft) =>
      _act(_repository.report(draft), changesVisibility: draft.block);

  Future<Failure?> block(SafetySubject subject) =>
      _act(_repository.block(subject));

  Future<Failure?> unblock(String id) async {
    final failure = await _act(_repository.unblock(id));
    if (failure == null && !isClosed && state.hasMore) {
      await load(); // Later rows have shifted onto earlier pages.
    } else if (failure == null && !isClosed) {
      emit(
        state.copyWith(
          accounts: state.accounts?.where((a) => a.id != id).toList(),
        ),
      );
    }
    return failure;
  }

  Future<void> load() async {
    final session = _session;
    emit(state.copyWith(accounts: null, loadFailure: null, busy: false));
    final result = await _repository.blocks(1);
    if (isClosed || session != _session) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        accounts: value.accounts,
        hasMore: value.hasMore,
        page: 1,
      ),
      Err(:final failure) => state.copyWith(loadFailure: failure),
    });
  }

  Future<Failure?> loadMore() async {
    if (state.busy) return null;
    final session = _session;
    final next = state.page + 1;
    emit(state.copyWith(busy: true));
    final result = await _repository.blocks(next);
    if (isClosed || session != _session) return null;
    switch (result) {
      case Ok(:final value):
        final seen = {for (final a in state.accounts!) a.id};
        emit(
          state.copyWith(
            busy: false,
            page: next,
            hasMore: value.hasMore,
            accounts: [
              ...state.accounts!,
              ...value.accounts.where((a) => !seen.contains(a.id)),
            ],
          ),
        );
        return null;
      case Err(:final failure):
        emit(state.copyWith(busy: false));
        return failure;
    }
  }
}

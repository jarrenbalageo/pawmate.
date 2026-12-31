import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../pets/domain/pet.dart';
import '../domain/pet_match.dart';

part 'matches_cubit.freezed.dart';

@freezed
abstract class MatchesState with _$MatchesState {
  const factory MatchesState({
    PetMode? mode,
    List<PetMatch>? matches,
    @Default(1) int page,
    @Default(false) bool hasMore,
    @Default(false) bool busy,
    Failure? loadFailure,
    Failure? actionFailure,
  }) = _MatchesState;
}

/// Shared so a match made in Discover shows up in the Matches tab.
class MatchesCubit extends Cubit<MatchesState> {
  MatchesCubit(this._repository) : super(const MatchesState());

  final MatchRepository _repository;
  int _generation = 0;

  bool _stale(int generation) => isClosed || generation != _generation;

  void reset() {
    _generation++;
    emit(const MatchesState());
  }

  Future<void> filter(PetMode? mode) async {
    if (mode == state.mode) return;
    emit(MatchesState(mode: mode));
    await load();
  }

  Future<void> load() async {
    final generation = ++_generation;
    emit(state.copyWith(loadFailure: null, actionFailure: null, busy: false));
    final result = await _repository.list(state.mode, 1);
    if (_stale(generation)) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        matches: value.matches,
        hasMore: value.hasMore,
        page: 1,
      ),
      Err(:final failure) when state.matches != null => state.copyWith(
        actionFailure: failure,
      ),
      Err(:final failure) => state.copyWith(loadFailure: failure),
    });
  }

  Future<void> loadMore() async {
    if (state.busy || !state.hasMore) return;
    final generation = _generation;
    final next = state.page + 1;
    emit(state.copyWith(busy: true));
    final result = await _repository.list(state.mode, next);
    if (_stale(generation)) return;
    final current = state.matches!;
    final seen = {for (final m in current) m.id};
    emit(switch (result) {
      Ok(:final value) => state.copyWith(
        busy: false,
        page: next,
        hasMore: value.hasMore,
        matches: [
          ...current,
          ...value.matches.where((m) => !seen.contains(m.id)),
        ],
      ),
      Err(:final failure) => state.copyWith(
        busy: false,
        actionFailure: failure,
      ),
    });
  }

  void added(PetMatch match) {
    final current = state.matches;
    if (current == null || (state.mode != null && state.mode != match.mode)) {
      return;
    }
    emit(
      state.copyWith(
        matches: [match, ...current.where((m) => m.id != match.id)],
      ),
    );
  }

  void clearActionFailure() => emit(state.copyWith(actionFailure: null));

  Future<Result<PetMatch>> fetch(String id) => _repository.get(id);

  Future<Result<void>> unmatch(String id) async {
    final result = await _repository.unmatch(id);
    if (result is Ok && !isClosed) {
      emit(
        state.copyWith(
          matches: state.matches?.where((m) => m.id != id).toList(),
        ),
      );
    }
    return result;
  }
}

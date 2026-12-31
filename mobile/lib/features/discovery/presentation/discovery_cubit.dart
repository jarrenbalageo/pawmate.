import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../matches/domain/pet_match.dart';
import '../../pets/domain/pet.dart';
import '../../pets/domain/pet_catalog.dart';
import '../../pets/domain/pet_repository.dart';
import '../domain/discovery.dart';

part 'discovery_cubit.freezed.dart';

@freezed
abstract class DiscoveryState with _$DiscoveryState {
  const factory DiscoveryState({
    Pet? pet,
    PetMode? mode,
    PetCatalog? catalog,
    List<Candidate>? candidates,
    @Default(DiscoveryFilters()) DiscoveryFilters filters,
    @Default(50) int defaultDistanceKm,
    PetMatch? newMatch,
    @Default(false) bool hasMore,
    @Default(false) bool busy,
    Failure? loadFailure,
    Failure? actionFailure,
  }) = _DiscoveryState;
}

class DiscoveryCubit extends Cubit<DiscoveryState> {
  DiscoveryCubit({
    required this._repository,
    required this._pets,
    required this._matches,
    required this._location,
    required this._onPetSaved,
    required this._onMatched,
    Stream<void>? blocksChanged,
  }) : super(const DiscoveryState()) {
    _blocks = blocksChanged?.listen((_) {
      if (state.pet == null) return;
      emit(state.copyWith(candidates: null));
      load();
    });
  }

  StreamSubscription<void>? _blocks;

  @override
  Future<void> close() {
    _blocks?.cancel();
    return super.close();
  }

  final DiscoveryRepository _repository;
  final PetRepository _pets;
  final MatchRepository _matches;
  final void Function(PetMatch match) _onMatched;
  final _inFlight = <Future<void>>{};
  final LocationSource _location;
  final void Function(Pet pet) _onPetSaved;
  int _generation = 0;

  /// Keeps the selection valid as the owner's pets change.
  void sync(List<Pet> pets) {
    final eligible = pets.where((p) => p.activeModes.isNotEmpty);
    final current = state.pet;
    final pet =
        eligible.where((p) => p.id == current?.id).firstOrNull ??
        eligible.firstOrNull;
    if (pet == current) return;
    if (pet == null) {
      _generation++;
      emit(const DiscoveryState());
    } else {
      _start(pet, state.mode);
    }
  }

  void selectPet(Pet pet) => _start(pet, state.mode);

  void selectMode(PetMode mode) {
    if (state.pet case final pet? when mode != state.mode) _start(pet, mode);
  }

  void _start(Pet pet, PetMode? preferred) {
    final modes = pet.activeModes;
    emit(
      DiscoveryState(
        pet: pet,
        mode: modes.contains(preferred) ? preferred : modes.first,
        catalog: state.catalog,
      ),
    );
    load();
  }

  Future<void> load() async {
    final (pet, mode) = (state.pet, state.mode);
    if (pet == null || mode == null) return;
    final generation = ++_generation;
    emit(state.copyWith(loadFailure: null, actionFailure: null, busy: false));
    await Future.wait(_inFlight.toList());
    if (_stale(generation)) return;
    final (catalog, result) = await (
      _pets.catalog(),
      _repository.search(pet.id, mode, 1),
    ).wait;
    if (_stale(generation)) return;
    switch ((catalog, result)) {
      case (Ok(value: final c), Ok(value: final page)):
        emit(
          state.copyWith(
            catalog: c,
            candidates: page.candidates,
            filters: page.filters,
            defaultDistanceKm: page.defaultDistanceKm,
            hasMore: page.hasMore,
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        emit(
          state.candidates == null
              ? state.copyWith(loadFailure: failure)
              : state.copyWith(actionFailure: failure),
        );
    }
  }

  /// Swiped pets leave the server's results, so the next batch is page 1.
  Future<void> loadMore() async {
    if (state.busy || !state.hasMore) return;
    final generation = _generation;
    await Future.wait(_inFlight.toList());
    if (_stale(generation)) return;
    final page = await _act(
      () => _repository.search(state.pet!.id, state.mode!, 1),
    );
    if (page == null || _stale(generation)) return;
    final seen = {for (final c in state.candidates!) c.id};
    emit(
      state.copyWith(
        candidates: [
          ...state.candidates!,
          ...page.candidates.where((c) => !seen.contains(c.id)),
        ],
        hasMore: page.hasMore,
      ),
    );
  }

  /// Removes the card at once and puts it back if saving fails.
  Future<void> swipe(Candidate candidate, SwipeAction action) async {
    final (pet, mode) = (state.pet, state.mode);
    final current = state.candidates;
    if (pet == null || mode == null || current == null) return;
    if (!current.any((c) => c.id == candidate.id)) return;
    emit(
      state.copyWith(
        candidates: current.where((c) => c.id != candidate.id).toList(),
      ),
    );

    final request = _matches.swipe(pet.id, candidate.id, mode, action);
    final settled = request.then<void>((_) {});
    _inFlight.add(settled);
    final result = await request;
    _inFlight.remove(settled);

    if (result case Ok(value: final match?)) _onMatched(match);
    if (isClosed || state.pet?.id != pet.id || state.mode != mode) return;

    switch (result) {
      case Ok(value: final match?):
        emit(state.copyWith(newMatch: match));
      case Ok():
        break;
      case Err(:final failure):
        final gone =
            failure is ValidationFailure &&
            const {
              'candidate_unavailable',
              'already_swiped',
            }.contains(failure.code);
        final now = state.candidates;
        emit(
          state.copyWith(
            actionFailure: failure,
            candidates: gone || now == null || now.contains(candidate)
                ? now
                : [candidate, ...now],
          ),
        );
    }
    if ((state.candidates?.length ?? 0) <= 3) await loadMore();
  }

  void clearMatch() => emit(state.copyWith(newMatch: null));

  Future<void> applyFilters(DiscoveryFilters filters) async {
    final generation = _generation;
    final saved = await _act(() async {
      final r = await _repository.saveFilters(
        state.pet!.id,
        state.mode!,
        filters,
      );
      return r.fold<Result<bool>>(Err.new, (_) => const Ok(true));
    });
    if (saved == null || _stale(generation)) return;
    emit(state.copyWith(filters: filters, candidates: null));
    await load();
  }

  Future<void> useMyLocation() async {
    final id = state.pet!.id;
    final pet = await _act<Pet>(() async {
      return switch (await _location.current()) {
        Err(:final failure) => Err(failure),
        Ok(:final value) => await _repository.saveLocation(id, value),
      };
    });
    if (pet == null) return;
    _onPetSaved(pet);
    if (state.pet?.id != id) return;
    emit(state.copyWith(pet: pet, candidates: null));
    await load();
  }

  void clearActionFailure() => emit(state.copyWith(actionFailure: null));

  bool _stale(int generation) => isClosed || generation != _generation;

  Future<T?> _act<T>(Future<Result<T>> Function() call) async {
    if (state.busy) return null;
    final generation = _generation;
    emit(state.copyWith(busy: true, actionFailure: null));
    final result = await call();
    if (_stale(generation)) return null;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(busy: false));
        return value;
      case Err(:final failure):
        emit(state.copyWith(busy: false, actionFailure: failure));
        return null;
    }
  }
}

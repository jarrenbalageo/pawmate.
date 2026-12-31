import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/media/photo_picker.dart';
import '../../domain/pet.dart';
import '../../domain/pet_repository.dart';

part 'pets_cubit.freezed.dart';

@freezed
abstract class PetsState with _$PetsState {
  const factory PetsState({
    List<Pet>? pets,
    Failure? loadFailure,
    Failure? actionFailure,
    @Default({}) Set<String> busy,
  }) = _PetsState;
}

/// Shared by the list and detail screens so both stay in sync.
class PetsCubit extends Cubit<PetsState> {
  PetsCubit(this._repository, [this._picker]) : super(const PetsState());

  final PetRepository _repository;
  final PhotoPicker? _picker;
  int _generation = 0;

  Future<void> load() async {
    final generation = _generation;
    emit(state.copyWith(loadFailure: null));
    final result = await _repository.list();
    if (isClosed || generation != _generation) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(pets: value),
      Err(:final failure) when state.pets != null => state.copyWith(
        actionFailure: failure,
      ),
      Err(:final failure) => state.copyWith(loadFailure: failure),
    });
  }

  void reset() {
    _generation++;
    emit(const PetsState());
  }

  void upsert(Pet pet) {
    final pets = state.pets;
    if (pets == null) return;
    final exists = pets.any((p) => p.id == pet.id);
    emit(
      state.copyWith(
        pets: exists
            ? [for (final p in pets) p.id == pet.id ? pet : p]
            : [...pets, pet],
      ),
    );
  }

  void clearActionFailure() => emit(state.copyWith(actionFailure: null));

  Future<void> toggleMode(String id, PetMode mode, bool active) =>
      _act(id, () => _repository.setMode(id, mode, active: active), upsert);

  Future<void> shareRecord(String id, String recordId, bool share) =>
      _act(id, () => _repository.shareHealthRecord(recordId, share), upsert);

  Future<bool> updateRecord(String id, HealthRecord record) =>
      _act(id, () => _repository.updateHealthRecord(record), upsert);

  Future<bool> removeRecord(String id, String recordId) =>
      _act(id, () => _repository.removeHealthRecord(id, recordId), upsert);

  Future<void> addDocument(String id, String recordId) async {
    if (state.busy.contains(id) || _picker == null) return;
    switch (await _picker.pick()) {
      case Ok(value: final bytes?):
        await _act(
          id,
          () => _repository.addRecordDocument(recordId, bytes),
          upsert,
        );
      case Err(:final failure):
        if (!isClosed) emit(state.copyWith(actionFailure: failure));
      case Ok():
        break;
    }
  }

  Future<void> removeDocument(String id, String recordId, String documentId) =>
      _act(
        id,
        () => _repository.removeRecordDocument(recordId, documentId),
        upsert,
      );

  Future<void> requestVerification(String id, String recordId) =>
      _act(id, () => _repository.requestVerification(id, recordId), upsert);

  /// Falls back to [current] so editing still works offline.
  Future<List<String>> recordTypes(String current) async =>
      (await _repository.catalog()).fold(
        (_) => [current],
        (c) => c.choices('record_type'),
      );

  Future<void> setStatus(String id, PetStatus status) =>
      _act(id, () => _repository.setStatus(id, status), upsert);

  Future<bool> delete(String id) => _act(
    id,
    () => _repository.delete(id),
    (_) => emit(
      state.copyWith(pets: state.pets?.where((p) => p.id != id).toList()),
    ),
  );

  Future<bool> _act<T>(
    String id,
    Future<Result<T>> Function() call,
    void Function(T value) apply,
  ) async {
    if (state.busy.contains(id)) return false;
    final generation = _generation;
    emit(state.copyWith(busy: {...state.busy, id}, actionFailure: null));
    final result = await call();
    if (isClosed || generation != _generation) return false;
    emit(state.copyWith(busy: {...state.busy}..remove(id)));
    switch (result) {
      case Ok(:final value):
        apply(value);
        return true;
      case Err(:final failure):
        emit(state.copyWith(actionFailure: failure));
        return false;
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/media/photo_picker.dart';
import '../../domain/pet.dart';
import '../../domain/pet_catalog.dart';
import '../../domain/pet_repository.dart';

part 'pet_editor_cubit.freezed.dart';

enum PetStep {
  basics('Photos and name', ['photos']),
  breed('Species and breed', ['species', 'breed']),
  age('Age and sex', ['sex', 'age']),
  traits('About your pet', [
    'size_category',
    'temperament_tags',
    'activity_level',
    'bio',
    'city_or_service_area',
  ]),
  modes('Choose modes', ['modes']),
  details('Mode details', []),
  review('Health records and review', []);

  const PetStep(this.title, this.fields);
  final String title;
  final List<String> fields;

  /// Accepts a step name or a missing-field key.
  static PetStep parse(String? value) => values.firstWhere(
    (s) => s.name == value || s.fields.contains(value),
    orElse: () => basics,
  );
}

@freezed
abstract class PetEditorState with _$PetEditorState {
  const PetEditorState._();

  const factory PetEditorState({
    PetCatalog? catalog,
    @Default(Pet()) Pet draft,
    @Default(Pet()) Pet saved,
    @Default({}) Map<PetMode, Map<String, Object?>> details,
    @Default(PetStep.basics) PetStep step,
    @Default(false) bool busy,
    @Default(false) bool done,
    Failure? loadFailure,
    Failure? failure,
  }) = _PetEditorState;

  bool get hasUnsavedChanges =>
      draft != saved ||
      saved.modes.any((m) => !_same(details[m.mode] ?? {}, m.details));

  static bool _same(Map<String, Object?> a, Map<String, Object?> b) =>
      const DeepCollectionEquality().equals(_clean(a), _clean(b));
}

Map<String, Object?> _clean(Map<String, Object?> details) => {
  for (final MapEntry(:key, :value) in details.entries)
    if (value != null &&
        !(value is String && value.trim().isEmpty) &&
        !(value is List && value.isEmpty))
      key: value is String ? value.trim() : value,
};

class PetEditorCubit extends Cubit<PetEditorState> {
  PetEditorCubit({
    required this._repository,
    required this._picker,
    required this._onSaved,
    this.petId,
    String? defaultCity,
    PetStep step = PetStep.basics,
  }) : super(_initial(defaultCity, step));

  static PetEditorState _initial(String? city, PetStep step) {
    final pet = Pet(city: city);
    return PetEditorState(draft: pet, saved: pet, step: step);
  }

  final PetRepository _repository;
  final PhotoPicker _picker;
  final void Function(Pet pet) _onSaved;
  final String? petId;

  Future<void> load() async {
    emit(state.copyWith(loadFailure: null));
    final (catalog, pet) = await (
      _repository.catalog(),
      petId == null
          ? Future<Result<Pet>>.value(Ok(state.saved))
          : _repository.get(petId!),
    ).wait;
    if (isClosed) return;
    switch ((catalog, pet)) {
      case (Ok(value: final c), Ok(value: final p)):
        emit(
          state.copyWith(
            catalog: c,
            draft: p,
            saved: p,
            details: {for (final m in p.modes) m.mode: m.details},
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        emit(state.copyWith(loadFailure: failure));
    }
  }

  void edit(Pet Function(Pet pet) change) =>
      emit(state.copyWith(draft: change(state.draft), failure: null));

  void editDetail(PetMode mode, String key, Object? value) => emit(
    state.copyWith(
      details: {
        ...state.details,
        mode: {...?state.details[mode], key: value},
      },
      failure: null,
    ),
  );

  Future<bool> save() async {
    if (state.draft.name.trim().isEmpty) {
      _fail(const ValidationFailure('Give your pet a name.'));
      return false;
    }
    if (state.draft.ageConfidence case 'exact' || 'estimated'
        when state.draft.dateOfBirth == null) {
      _fail(
        const ValidationFailure('Enter your pet’s age, or choose “Not sure”.'),
      );
      return false;
    }
    if (state.draft.isNew || state.draft != state.saved) {
      if (!await _run(() => _repository.save(state.draft), replace: true)) {
        return false;
      }
    }
    for (final m in state.saved.modes) {
      final local = _clean(state.details[m.mode] ?? {});
      if (PetEditorState._same(local, m.details)) continue;
      final ok = await _run(
        () => _repository.setMode(state.saved.id, m.mode, details: local),
      );
      if (!ok) return false;
    }
    return true;
  }

  Future<void> goTo(PetStep step) async {
    if (await save() && !isClosed) {
      emit(state.copyWith(step: _skipEmpty(step), failure: null));
    }
  }

  Future<void> next() => goTo(PetStep.values[state.step.index + 1]);

  void back() {
    if (state.step.index == 0 || state.busy) return;
    emit(
      state.copyWith(
        step: _skipEmpty(PetStep.values[state.step.index - 1], -1),
        failure: null,
      ),
    );
  }

  PetStep _skipEmpty(PetStep step, [int direction = 1]) =>
      step == PetStep.details && state.saved.modes.isEmpty
      ? PetStep.values[step.index + direction]
      : step;

  Future<void> finish({required bool activate}) async {
    if (!await save()) return;
    if (activate &&
        !await _run(
          () => _repository.setStatus(state.saved.id, PetStatus.active),
        )) {
      return;
    }
    if (!isClosed) emit(state.copyWith(done: true));
  }

  Future<void> addPhoto() async {
    if (state.busy || !await save()) return;
    final picked = await _picker.pick();
    if (isClosed) return;
    switch (picked) {
      case Ok(value: final bytes?):
        await _run(() => _repository.addPhoto(state.saved.id, bytes));
      case Err(:final failure):
        _fail(failure);
      case Ok():
        break;
    }
  }

  Future<void> removePhoto(String photoId) =>
      _run(() => _repository.removePhoto(state.saved.id, photoId));

  Future<void> toggleMode(PetMode mode, bool selected) => _run(
    () => selected
        ? _repository.setMode(state.saved.id, mode)
        : _repository.removeMode(state.saved.id, mode),
  );

  Future<void> shareDetails(PetMode mode, bool share) => _run(
    () => _repository.setMode(state.saved.id, mode, shareDetails: share),
  );

  Future<void> shareRecord(String recordId, bool share) =>
      _run(() => _repository.shareHealthRecord(recordId, share));

  Future<bool> addRecord(HealthRecord record) =>
      _run(() => _repository.addHealthRecord(state.saved.id, record));

  Future<void> removeRecord(String recordId) =>
      _run(() => _repository.removeHealthRecord(state.saved.id, recordId));

  /// Picks up changes made on the record page.
  Future<void> refreshRecords() => _run(() => _repository.get(state.saved.id));

  void reportFailure(Failure failure) {
    if (!isClosed) _fail(failure);
  }

  void _fail(Failure failure) => emit(state.copyWith(failure: failure));

  Future<bool> _run(
    Future<Result<Pet>> Function() call, {
    bool replace = false,
  }) async {
    if (state.busy) return false;
    emit(state.copyWith(busy: true, failure: null));
    final result = await call();
    if (result case Ok(:final value)) _onSaved(value);
    if (isClosed) return false;
    switch (result) {
      case Err(:final failure):
        emit(state.copyWith(busy: false, failure: failure));
        return false;
      case Ok(value: final pet):
        emit(
          state.copyWith(
            busy: false,
            saved: pet,
            // Keep unsaved edits when only a sub-resource changed.
            draft: replace
                ? pet
                : state.draft.copyWith(
                    status: pet.status,
                    completeness: pet.completeness,
                    missingFields: pet.missingFields,
                    photos: pet.photos,
                    modes: pet.modes,
                    healthRecords: pet.healthRecords,
                  ),
            details: {
              for (final m in pet.modes)
                m.mode: state.details[m.mode] ?? m.details,
            },
          ),
        );
        return true;
    }
  }
}

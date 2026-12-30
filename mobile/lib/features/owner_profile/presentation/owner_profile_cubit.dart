import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/result.dart';
import '../../../core/media/photo_picker.dart';
import '../domain/owner_profile.dart';

part 'owner_profile_cubit.freezed.dart';

@freezed
abstract class OwnerProfileState with _$OwnerProfileState {
  const factory OwnerProfileState({
    @Default(false) bool saving,
    @Default(false) bool saved,
    Uint8List? newPhoto,
    @Default(false) bool removePhoto,
    Failure? failure,
  }) = _OwnerProfileState;
}

class OwnerProfileCubit extends Cubit<OwnerProfileState> {
  OwnerProfileCubit(this._repository, this._picker)
    : super(const OwnerProfileState());

  final OwnerProfileRepository _repository;
  final PhotoPicker _picker;

  Future<void> pickPhoto() async {
    final result = await _picker.pick();
    if (isClosed) return;
    switch (result) {
      case Ok(value: final bytes?):
        emit(
          state.copyWith(newPhoto: bytes, removePhoto: false, failure: null),
        );
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
      case Ok():
        break;
    }
  }

  void removePhoto() =>
      emit(state.copyWith(newPhoto: null, removePhoto: true, failure: null));

  void clearFailure() {
    if (state.failure != null) emit(state.copyWith(failure: null));
  }

  Future<void> save(OwnerProfile profile) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true, saved: false, failure: null));

    var result = await _repository.save(profile);
    // The photo endpoint needs an existing profile.
    if (result is Ok) {
      if (state.newPhoto case final bytes?) {
        result = await _repository.setPhoto(bytes);
      } else if (state.removePhoto && profile.photoUrl != null) {
        result = await _repository.removePhoto();
      }
    }
    if (isClosed) return;
    emit(switch (result) {
      Ok() => const OwnerProfileState(saved: true),
      Err(:final failure) => state.copyWith(saving: false, failure: failure),
    });
  }
}

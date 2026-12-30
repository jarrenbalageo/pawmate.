import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';

part 'auth_form_state.freezed.dart';

@freezed
sealed class AuthFormState with _$AuthFormState {
  const factory AuthFormState.idle() = AuthFormIdle;
  const factory AuthFormState.submitting() = AuthFormSubmitting;
  const factory AuthFormState.success(String email) = AuthFormSuccess;
  const factory AuthFormState.failure(Failure failure) = AuthFormFailure;
}

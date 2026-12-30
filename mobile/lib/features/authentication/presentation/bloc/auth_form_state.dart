import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/errors/failure.dart';

part 'auth_form_state.freezed.dart';

enum AuthAction { submit, resend }

@freezed
sealed class AuthFormState with _$AuthFormState {
  const factory AuthFormState.idle() = AuthFormIdle;
  const factory AuthFormState.submitting(AuthAction action) =
      AuthFormSubmitting;
  const factory AuthFormState.success(AuthAction action) = AuthFormSuccess;
  const factory AuthFormState.failure(Failure failure) = AuthFormFailure;
}

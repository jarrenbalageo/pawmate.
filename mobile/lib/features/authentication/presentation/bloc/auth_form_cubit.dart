import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_form_state.dart';

class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repository) : super(const AuthFormState.idle());

  final AuthRepository _repository;

  Future<void> register(String email, String password) =>
      _run(() => Register(_repository)((email: email, password: password)));

  Future<void> login(String email, String password) =>
      _run(() => Login(_repository)((email: email, password: password)));

  Future<void> requestPasswordReset(String email) =>
      _run(() => RequestPasswordReset(_repository)(email));

  Future<void> resetPassword(String email, String code, String password) =>
      _run(
        () => ResetPassword(_repository)(
          email: email,
          code: code,
          password: password,
        ),
      );

  Future<void> verifyEmail(String code) =>
      _run(() => VerifyEmail(_repository)(code));

  Future<void> resendVerification() =>
      _run(ResendVerification(_repository).call, AuthAction.resend);

  Future<void> acceptConsents(List<PendingConsent> consents) =>
      _run(() => AcceptConsents(_repository)(consents));

  /// Server field errors would otherwise block resubmission.
  void clearFailure() {
    if (state is AuthFormFailure) emit(const AuthFormState.idle());
  }

  Future<void> _run(
    Future<Result<Object?>> Function() call, [
    AuthAction action = AuthAction.submit,
  ]) async {
    if (state is AuthFormSubmitting) return;
    emit(AuthFormState.submitting(action));
    Result<Object?> result;
    try {
      result = await call();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      result = const Err(ServerFailure());
    }
    if (isClosed) return;
    emit(
      result.fold(AuthFormState.failure, (_) => AuthFormState.success(action)),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_form_state.dart';

class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit({
    required this._register,
    required this._login,
    required this._requestPasswordReset,
    required this._resendVerification,
  }) : super(const AuthFormState.idle());

  final Register _register;
  final Login _login;
  final RequestPasswordReset _requestPasswordReset;
  final ResendVerification _resendVerification;

  Future<void> register(String email, String password) =>
      _submit(email, () => _register((email: email, password: password)));

  Future<void> login(String email, String password) =>
      _submit(email, () => _login((email: email, password: password)));

  Future<void> requestPasswordReset(String email) =>
      _submit(email, () => _requestPasswordReset(email));

  Future<void> resendVerification(String email) =>
      _submit(email, () => _resendVerification(email));

  /// Server field errors would otherwise block resubmission.
  void clearFailure() {
    if (state is AuthFormFailure) emit(const AuthFormState.idle());
  }

  Future<void> _submit(
    String email,
    Future<Result<void>> Function() action,
  ) async {
    if (state is AuthFormSubmitting) return;
    emit(const AuthFormState.submitting());
    Result<void> result;
    try {
      result = await action();
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      result = const Err(ServerFailure());
    }
    if (isClosed) return;
    emit(
      result.fold(
        AuthFormState.failure,
        (_) => AuthFormState.success(email.trim()),
      ),
    );
  }
}

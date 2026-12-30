import '../../../../core/errors/result.dart';

abstract interface class AuthRepository {
  Future<Result<void>> register({
    required String email,
    required String password,
  });

  Future<Result<void>> login({required String email, required String password});

  Future<Result<void>> requestPasswordReset({required String email});

  Future<Result<void>> resendVerification({required String email});
}

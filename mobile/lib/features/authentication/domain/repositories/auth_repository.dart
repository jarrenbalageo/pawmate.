import '../../../../core/errors/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  /// Emits on every sign-in, account update, and sign-out (null).
  Stream<AuthUser?> get sessionChanges;

  /// Returns null when there is no stored session.
  Future<Result<AuthUser?>> restoreSession();

  Future<Result<AuthUser>> register({
    required String email,
    required String password,
  });

  Future<Result<AuthUser>> login({
    required String email,
    required String password,
  });

  Future<Result<void>> logout();

  Future<Result<void>> requestPasswordReset({required String email});

  Future<Result<void>> resetPassword({
    required String email,
    required String code,
    required String password,
  });

  Future<Result<AuthUser>> verifyEmail({required String code});

  Future<Result<void>> resendVerification();

  Future<Result<AuthUser>> acceptConsents(List<PendingConsent> consents);

  Future<Result<AuthUser>> withdrawConsent(String type);

  Future<Result<void>> exportData();

  Future<Result<void>> deleteAccount(String password);
}

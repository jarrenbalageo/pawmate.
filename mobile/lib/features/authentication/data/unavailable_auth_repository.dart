import '../../../../core/errors/failure.dart';
import '../../../../core/errors/result.dart';
import '../domain/repositories/auth_repository.dart';

// TODO(api): replace with the /api/v1/auth implementation.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  static const failure = UnavailableFailure(
    'Accounts aren’t available yet. This early build isn’t connected to a server.',
  );

  Future<Result<void>> get _unavailable async => const Err(failure);

  @override
  Future<Result<void>> register({
    required String email,
    required String password,
  }) => _unavailable;

  @override
  Future<Result<void>> login({
    required String email,
    required String password,
  }) => _unavailable;

  @override
  Future<Result<void>> requestPasswordReset({required String email}) =>
      _unavailable;

  @override
  Future<Result<void>> resendVerification({required String email}) =>
      _unavailable;
}

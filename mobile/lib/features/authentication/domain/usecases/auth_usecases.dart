import '../../../../core/errors/result.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

typedef Credentials = ({String email, String password});

String _normalize(String email) => email.trim().toLowerCase();

class Register {
  const Register(this._repository);
  final AuthRepository _repository;

  Future<Result<AuthUser>> call(Credentials c) =>
      _repository.register(email: _normalize(c.email), password: c.password);
}

class Login {
  const Login(this._repository);
  final AuthRepository _repository;

  Future<Result<AuthUser>> call(Credentials c) =>
      _repository.login(email: _normalize(c.email), password: c.password);
}

class RequestPasswordReset {
  const RequestPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.requestPasswordReset(email: _normalize(email));
}

class ResetPassword {
  const ResetPassword(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call({
    required String email,
    required String code,
    required String password,
  }) => _repository.resetPassword(
    email: _normalize(email),
    code: code.trim(),
    password: password,
  );
}

class VerifyEmail {
  const VerifyEmail(this._repository);
  final AuthRepository _repository;

  Future<Result<AuthUser>> call(String code) =>
      _repository.verifyEmail(code: code.trim());
}

class ResendVerification {
  const ResendVerification(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call() => _repository.resendVerification();
}

class AcceptConsents {
  const AcceptConsents(this._repository);
  final AuthRepository _repository;

  Future<Result<AuthUser>> call(List<PendingConsent> consents) =>
      _repository.acceptConsents(consents);
}

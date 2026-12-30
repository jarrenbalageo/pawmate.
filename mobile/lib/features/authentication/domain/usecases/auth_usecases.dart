import '../../../../core/errors/result.dart';
import '../repositories/auth_repository.dart';

typedef Credentials = ({String email, String password});

class Register {
  const Register(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(Credentials c) =>
      _repository.register(email: c.email.trim(), password: c.password);
}

class Login {
  const Login(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(Credentials c) =>
      _repository.login(email: c.email.trim(), password: c.password);
}

class RequestPasswordReset {
  const RequestPasswordReset(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.requestPasswordReset(email: email.trim());
}

class ResendVerification {
  const ResendVerification(this._repository);
  final AuthRepository _repository;

  Future<Result<void>> call(String email) =>
      _repository.resendVerification(email: email.trim());
}

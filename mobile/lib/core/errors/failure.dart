sealed class Failure {
  const Failure(this.message);

  /// Safe to show to the user.
  final String message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Check your connection and try again.',
  ]);
}

final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Something went wrong on our side. Try again shortly.',
  ]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});

  final Map<String, String> fieldErrors;
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

final class UnavailableFailure extends Failure {
  const UnavailableFailure(super.message);
}

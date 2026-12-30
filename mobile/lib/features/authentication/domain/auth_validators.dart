abstract final class AuthValidators {
  // TODO(api): align with the server's password policy.
  static const minPasswordLength = 8;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) {
    final input = value?.trim() ?? '';
    if (input.isEmpty) return 'Enter your email address.';
    if (!_email.hasMatch(input)) {
      return 'Enter a valid email, like name@example.com.';
    }
    return null;
  }

  static String? existingPassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password.' : null;

  static String? newPassword(String? value) {
    final input = value ?? '';
    if (input.isEmpty) return 'Create a password.';
    if (input.length < minPasswordLength) {
      return 'Use at least $minPasswordLength characters.';
    }
    return null;
  }
}

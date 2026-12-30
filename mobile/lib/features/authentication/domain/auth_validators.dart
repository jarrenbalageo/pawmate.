/// Mirrors the server rules in api/app/Http/Requests/AuthRequest.php.
abstract final class AuthValidators {
  static const minPasswordLength = 8;
  static const maxPasswordLength = 72;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _number = RegExp(r'\p{N}', unicode: true);
  static final _code = RegExp(r'^\d{6}$');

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
    if (input.length > maxPasswordLength) {
      return 'Use $maxPasswordLength characters or fewer.';
    }
    if (!_letter.hasMatch(input) || !_number.hasMatch(input)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? code(String? value) => _code.hasMatch(value?.trim() ?? '')
      ? null
      : 'Enter the 6-digit code from your email.';
}

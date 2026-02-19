/// Local, offline validation rules used by the auth screens.
class AuthValidation {
  /// Number of digits in the verification code.
  static const codeLength = 4;

  /// Minimum password length.
  static const minPasswordLength = 8;

  static final _email = RegExp(r'^[A-Z0-9a-z._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  static bool isValidEmail(String value) => _email.hasMatch(value.trim());

  /// Returns a user-facing message, or `null` when the password is acceptable.
  static String? passwordIssue(String value) {
    if (value.runes.length < minPasswordLength) {
      return 'Use at least $minPasswordLength characters.';
    }
    if (!RegExp('[A-Za-z]').hasMatch(value) || !RegExp('[0-9]').hasMatch(value)) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }
}

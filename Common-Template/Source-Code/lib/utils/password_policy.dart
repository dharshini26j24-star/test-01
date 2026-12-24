/// Shared password rules for registration, password change and reset.
class PasswordPolicy {
  const PasswordPolicy._();

  static const int minLength = 8;

  static const List<String> requirements = [
    'At least 8 characters',
    'One uppercase letter (A-Z)',
    'One lowercase letter (a-z)',
    'One number (0-9)',
    'One symbol (!@#\$%...)',
  ];

  static const String summary =
      'Use at least 8 characters with an uppercase letter, a lowercase letter, '
      'a number and a symbol.';

  /// Returns the unmet requirement labels for [password].
  static List<String> unmet(String password) {
    final issues = <String>[];
    if (password.length < minLength) issues.add(requirements[0]);
    if (!RegExp(r'[A-Z]').hasMatch(password)) issues.add(requirements[1]);
    if (!RegExp(r'[a-z]').hasMatch(password)) issues.add(requirements[2]);
    if (!RegExp(r'[0-9]').hasMatch(password)) issues.add(requirements[3]);
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) issues.add(requirements[4]);
    return issues;
  }

  static bool isStrong(String password) => unmet(password).isEmpty;
}

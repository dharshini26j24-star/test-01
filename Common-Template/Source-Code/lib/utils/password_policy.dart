/// Shared password rules for registration, password change and reset.
enum PasswordRule { minLength, uppercase, lowercase, number, symbol }

class PasswordPolicy {
  const PasswordPolicy._();

  static const int minLength = 8;

  /// Returns the unmet rules for [password].
  static List<PasswordRule> unmet(String password) {
    final issues = <PasswordRule>[];
    if (password.length < minLength) issues.add(PasswordRule.minLength);
    if (!RegExp(r'[A-Z]').hasMatch(password)) issues.add(PasswordRule.uppercase);
    if (!RegExp(r'[a-z]').hasMatch(password)) issues.add(PasswordRule.lowercase);
    if (!RegExp(r'[0-9]').hasMatch(password)) issues.add(PasswordRule.number);
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      issues.add(PasswordRule.symbol);
    }
    return issues;
  }

  static bool isStrong(String password) => unmet(password).isEmpty;
}

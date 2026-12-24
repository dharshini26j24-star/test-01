import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/password_policy.dart';

/// Error codes returned by [AuthService]; the UI localizes them.
enum AuthError {
  emailRequired,
  invalidEmail,
  weakPassword,
  passwordsDoNotMatch,
  emailInUse,
  missingCredentials,
  invalidCredentials,
  notSignedIn,
  accountNotFound,
  currentPasswordIncorrect,
  newPasswordWeak,
  newPasswordSame,
  invalidRecovery,
}

/// Outcome of an authentication operation.
class AuthResult {
  const AuthResult.success({this.recoveryCode})
      : ok = true,
        error = null;

  const AuthResult.failure(this.error)
      : ok = false,
        recoveryCode = null;

  final bool ok;
  final AuthError? error;

  /// One-time recovery code returned only when registering a new account.
  final String? recoveryCode;
}

/// Local, offline-first authentication for LICENSIA.
///
/// Passwords are never stored in plain text: each account keeps a random salt
/// and a PBKDF2-HMAC-SHA256 hash. The session is the signed-in email stored in
/// local preferences so the user stays signed in across restarts.
class AuthService extends ChangeNotifier {
  AuthService(this._prefs, {this.iterations = 60000}) {
    _currentEmail = _prefs.getString(_sessionKey);
  }

  static const String _usersKey = 'licensia.auth.users';
  static const String _sessionKey = 'licensia.auth.session';
  static const int _saltLength = 16;
  static const int _keyLength = 32;
  static const String _recoveryAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  final SharedPreferences _prefs;
  final int iterations;
  String? _currentEmail;

  bool get isLoggedIn => _currentEmail != null;
  String? get currentEmail => _currentEmail;

  static AuthError? validateEmail(String email) {
    final value = email.trim();
    if (value.isEmpty) return AuthError.emailRequired;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return AuthError.invalidEmail;
    }
    return null;
  }

  Future<AuthResult> register({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final normalized = email.trim().toLowerCase();
    final emailError = validateEmail(normalized);
    if (emailError != null) return AuthResult.failure(emailError);

    final issues = PasswordPolicy.unmet(password);
    if (issues.isNotEmpty) return const AuthResult.failure(AuthError.weakPassword);
    if (password != confirmPassword) {
      return const AuthResult.failure(AuthError.passwordsDoNotMatch);
    }

    final users = _readUsers();
    if (users.containsKey(normalized)) {
      return const AuthResult.failure(AuthError.emailInUse);
    }

    final salt = _generateSalt();
    final recoveryCode = _generateRecoveryCode();
    final recoverySalt = _generateSalt();

    users[normalized] = <String, dynamic>{
      'salt': base64Encode(salt),
      'hash': base64Encode(_hashPassword(password, salt, iterations)),
      'iterations': iterations,
      'recoverySalt': base64Encode(recoverySalt),
      'recoveryHash': base64Encode(
        _hashPassword(_normalizeRecovery(recoveryCode), recoverySalt, iterations),
      ),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };

    await _writeUsers(users);
    await _setSession(normalized);
    return AuthResult.success(recoveryCode: recoveryCode);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return const AuthResult.failure(AuthError.missingCredentials);
    }

    final record = _readUsers()[normalized];
    if (record is! Map<String, dynamic>) {
      return const AuthResult.failure(AuthError.invalidCredentials);
    }
    if (!_verifyPassword(password, record)) {
      return const AuthResult.failure(AuthError.invalidCredentials);
    }

    await _setSession(normalized);
    return const AuthResult.success();
  }

  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
    _currentEmail = null;
    notifyListeners();
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    final email = _currentEmail;
    if (email == null) {
      return const AuthResult.failure(AuthError.notSignedIn);
    }

    final users = _readUsers();
    final record = users[email];
    if (record is! Map<String, dynamic>) {
      return const AuthResult.failure(AuthError.accountNotFound);
    }
    if (!_verifyPassword(currentPassword, record)) {
      return const AuthResult.failure(AuthError.currentPasswordIncorrect);
    }

    final issues = PasswordPolicy.unmet(newPassword);
    if (issues.isNotEmpty) {
      return const AuthResult.failure(AuthError.newPasswordWeak);
    }
    if (newPassword != confirmNewPassword) {
      return const AuthResult.failure(AuthError.passwordsDoNotMatch);
    }
    if (newPassword == currentPassword) {
      return const AuthResult.failure(AuthError.newPasswordSame);
    }

    final salt = _generateSalt();
    record['salt'] = base64Encode(salt);
    record['hash'] = base64Encode(_hashPassword(newPassword, salt, iterations));
    record['iterations'] = iterations;
    users[email] = record;

    await _writeUsers(users);
    return const AuthResult.success();
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String recoveryCode,
    required String newPassword,
    required String confirmNewPassword,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();
    final record = users[normalized];
    if (record is! Map<String, dynamic>) {
      return const AuthResult.failure(AuthError.invalidRecovery);
    }

    final recoverySalt = record['recoverySalt'];
    final recoveryHash = record['recoveryHash'];
    if (recoverySalt is! String || recoveryHash is! String) {
      return const AuthResult.failure(AuthError.invalidRecovery);
    }

    final iterations = record['iterations'] as int? ?? this.iterations;
    final actual = _hashPassword(
      _normalizeRecovery(recoveryCode),
      base64Decode(recoverySalt),
      iterations,
    );
    if (!_constantTimeEquals(actual, base64Decode(recoveryHash))) {
      return const AuthResult.failure(AuthError.invalidRecovery);
    }

    final issues = PasswordPolicy.unmet(newPassword);
    if (issues.isNotEmpty) {
      return const AuthResult.failure(AuthError.newPasswordWeak);
    }
    if (newPassword != confirmNewPassword) {
      return const AuthResult.failure(AuthError.passwordsDoNotMatch);
    }

    final salt = _generateSalt();
    record['salt'] = base64Encode(salt);
    record['hash'] = base64Encode(_hashPassword(newPassword, salt, iterations));
    record['iterations'] = iterations;
    users[normalized] = record;

    await _writeUsers(users);
    return const AuthResult.success();
  }

  Future<void> _setSession(String email) async {
    await _prefs.setString(_sessionKey, email);
    _currentEmail = email;
    notifyListeners();
  }

  bool _verifyPassword(String password, Map<String, dynamic> record) {
    final salt = record['salt'];
    final hash = record['hash'];
    if (salt is! String || hash is! String) return false;
    final iterations = record['iterations'] as int? ?? this.iterations;
    final actual = _hashPassword(password, base64Decode(salt), iterations);
    return _constantTimeEquals(actual, base64Decode(hash));
  }

  Map<String, dynamic> _readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Corrupt data is treated as no accounts rather than crashing.
    }
    return <String, dynamic>{};
  }

  Future<void> _writeUsers(Map<String, dynamic> users) =>
      _prefs.setString(_usersKey, jsonEncode(users));

  List<int> _generateSalt() {
    final random = Random.secure();
    return List<int>.generate(_saltLength, (_) => random.nextInt(256));
  }

  String _generateRecoveryCode() {
    final random = Random.secure();
    final chars = List<String>.generate(
      12,
      (_) => _recoveryAlphabet[random.nextInt(_recoveryAlphabet.length)],
    );
    return '${chars.sublist(0, 4).join()}-'
        '${chars.sublist(4, 8).join()}-'
        '${chars.sublist(8, 12).join()}';
  }

  String _normalizeRecovery(String code) =>
      code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  List<int> _hashPassword(String password, List<int> salt, int iterations) {
    return _pbkdf2(utf8.encode(password), salt, iterations, _keyLength);
  }

  /// PBKDF2-HMAC-SHA256 key derivation.
  List<int> _pbkdf2(
    List<int> password,
    List<int> salt,
    int iterations,
    int length,
  ) {
    final hmac = Hmac(sha256, password);
    final blockCount = (length / 32).ceil();
    final output = <int>[];

    for (var block = 1; block <= blockCount; block++) {
      var u = hmac.convert(<int>[
        ...salt,
        (block >> 24) & 0xff,
        (block >> 16) & 0xff,
        (block >> 8) & 0xff,
        block & 0xff,
      ]).bytes;
      final t = List<int>.from(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      output.addAll(t);
    }

    return output.sublist(0, length);
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

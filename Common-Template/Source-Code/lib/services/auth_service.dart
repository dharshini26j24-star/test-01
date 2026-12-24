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

/// Access level for a local LICENSIA account.
enum UserRole { learner, admin }

/// Public account details shown in the admin panel (never includes hashes).
class LocalUser {
  const LocalUser({
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final String email;
  final UserRole role;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;
}

/// Outcome of an authentication operation.
class AuthResult {
  const AuthResult.success({this.recoveryCode}) : ok = true, error = null;

  const AuthResult.failure(this.error) : ok = false, recoveryCode = null;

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
    _migrateAdminRole();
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

  UserRole? get currentRole {
    final email = _currentEmail;
    if (email == null) return null;
    return roleFor(email);
  }

  bool get isAdmin => currentRole == UserRole.admin;

  UserRole roleFor(String email) {
    final record = _readUsers()[email.trim().toLowerCase()];
    if (record is Map<String, dynamic> && record['role'] == 'admin') {
      return UserRole.admin;
    }
    return UserRole.learner;
  }

  /// All local accounts ordered by creation time, without password data.
  List<LocalUser> get users {
    final users = _readUsers();
    final result = <LocalUser>[];
    for (final entry in users.entries) {
      final record = entry.value;
      if (record is! Map<String, dynamic>) continue;
      result.add(
        LocalUser(
          email: entry.key,
          role: record['role'] == 'admin' ? UserRole.admin : UserRole.learner,
          createdAt: DateTime.tryParse(record['createdAt'] as String? ?? ''),
        ),
      );
    }
    result.sort((a, b) {
      final aDate = a.createdAt;
      final bDate = b.createdAt;
      if (aDate != null && bDate != null) {
        final byDate = aDate.compareTo(bDate);
        if (byDate != 0) return byDate;
      } else if (aDate != null) {
        return -1;
      } else if (bDate != null) {
        return 1;
      }
      return a.email.compareTo(b.email);
    });
    return List<LocalUser>.unmodifiable(result);
  }

  int get adminCount =>
      users.where((user) => user.role == UserRole.admin).length;

  /// Promotes or demotes a local account while keeping at least one admin.
  Future<bool> setUserRole(String email, UserRole role) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();
    final record = users[normalized];
    if (record is! Map<String, dynamic>) return false;

    final currentlyAdmin = record['role'] == 'admin';
    if (currentlyAdmin &&
        role != UserRole.admin &&
        users.values
                .where((item) => item is Map && item['role'] == 'admin')
                .length <=
            1) {
      return false;
    }
    record['role'] = role == UserRole.admin ? 'admin' : 'learner';
    users[normalized] = record;
    await _writeUsers(users);
    notifyListeners();
    return true;
  }

  /// Deletes another local account; the signed-in user and the last admin
  /// cannot be removed.
  Future<bool> deleteUser(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized == _currentEmail) return false;
    final users = _readUsers();
    final record = users[normalized];
    if (record is! Map<String, dynamic>) return false;
    if (record['role'] == 'admin' &&
        users.values
                .where((item) => item is Map && item['role'] == 'admin')
                .length <=
            1) {
      return false;
    }
    users.remove(normalized);
    await _writeUsers(users);
    notifyListeners();
    return true;
  }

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
    if (issues.isNotEmpty) {
      return const AuthResult.failure(AuthError.weakPassword);
    }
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
    final hasAdmin = users.values.any(
      (record) => record is Map && record['role'] == 'admin',
    );

    users[normalized] = <String, dynamic>{
      'salt': base64Encode(salt),
      'hash': base64Encode(_hashPassword(password, salt, iterations)),
      'iterations': iterations,
      'recoverySalt': base64Encode(recoverySalt),
      'recoveryHash': base64Encode(
        _hashPassword(
          _normalizeRecovery(recoveryCode),
          recoverySalt,
          iterations,
        ),
      ),
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'role': hasAdmin ? 'learner' : 'admin',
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

  /// Existing installs created before roles existed: the first account becomes
  /// the local admin so the admin panel remains reachable.
  void _migrateAdminRole() {
    final users = _readUsers();
    if (users.isEmpty) return;
    final hasAdmin = users.values.any(
      (record) => record is Map && record['role'] == 'admin',
    );
    if (hasAdmin) return;
    final firstKey = users.keys.first;
    final first = users[firstKey];
    if (first is Map<String, dynamic>) {
      first['role'] = 'admin';
      unawaited(_writeUsers(users));
    }
  }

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

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/password_policy.dart';
import 'api_client.dart';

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
  rateLimited,
  serverUnavailable,
}

/// Access level for a LICENSIA account.
enum UserRole { learner, admin }

/// Public account details shown in the admin panel (never includes hashes).
class LocalUser {
  const LocalUser({
    this.id,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  /// Server-side identifier when the account is managed by the REST API.
  final String? id;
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

  /// One-time recovery code returned when registering or resetting a password.
  final String? recoveryCode;
}

/// Authentication for LICENSIA with offline-first fallback.
///
/// When an [api] client is provided the backend is authoritative: passwords
/// are verified against bcrypt hashes in MongoDB and the session uses short
/// lived JWT access tokens plus rotating refresh tokens. Account details and
/// a locally derived password hash are cached so the same credentials keep
/// working when the device is offline. Without [api] the service works fully
/// on-device using PBKDF2-HMAC-SHA256 hashes stored in local preferences.
class AuthService extends ChangeNotifier {
  AuthService(this._prefs, {this.iterations = 60000, this.api}) {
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

  /// REST client used in cloud mode; `null` means purely on-device auth.
  final ApiClient? api;

  String? _currentEmail;
  List<LocalUser>? _remoteUsers;

  bool get isLoggedIn => _currentEmail != null;
  String? get currentEmail => _currentEmail;

  UserRole? get currentRole {
    final email = _currentEmail;
    if (email == null) return null;
    return roleFor(email);
  }

  bool get isAdmin => currentRole == UserRole.admin;

  UserRole roleFor(String email) {
    final normalized = email.trim().toLowerCase();
    // The latest server account list is authoritative when available.
    final remote = _remoteUsers;
    if (remote != null) {
      for (final user in remote) {
        if (user.email == normalized) return user.role;
      }
    }
    final record = _readUsers()[normalized];
    if (record is Map<String, dynamic> && record['role'] == 'admin') {
      return UserRole.admin;
    }
    return UserRole.learner;
  }

  /// Accounts ordered by creation time, without password data.
  ///
  /// In cloud mode this is the cached list fetched from `GET /users`; in
  /// offline mode it is derived from local preferences.
  List<LocalUser> get users {
    final remote = _remoteUsers;
    if (remote != null) return remote;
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

  /// Refreshes the account list from the backend (admin only).
  Future<bool> refreshUsers() async {
    final client = api;
    if (client == null || !client.hasSession || !isAdmin) return false;
    try {
      final data = await client.get('/users');
      final raw = data is Map ? data['users'] : null;
      if (raw is! List) return false;
      final parsed = <LocalUser>[];
      for (final item in raw) {
        final user = _parseRemoteUser(item);
        if (user != null) parsed.add(user);
      }
      parsed.sort((a, b) => a.email.compareTo(b.email));
      _remoteUsers = List<LocalUser>.unmodifiable(parsed);

      // Mirror server roles into the local cache so offline role checks match.
      final localUsers = _readUsers();
      var changed = false;
      for (final user in parsed) {
        final record = localUsers[user.email];
        if (record is Map<String, dynamic> &&
            record['role'] != user.role.name) {
          record['role'] = user.role.name;
          changed = true;
        }
      }
      if (changed) await _writeUsers(localUsers);
      notifyListeners();
      return true;
    } on ApiException {
      return false;
    }
  }

  /// Promotes or demotes an account while keeping at least one admin.
  Future<bool> setUserRole(String email, UserRole role) async {
    final normalized = email.trim().toLowerCase();
    final client = api;
    if (client != null) {
      final target = _findRemoteUser(normalized);
      final id = target?.id;
      if (id == null) return false;
      try {
        final data = await client.patch(
          '/users/$id/role',
          body: {'role': role.name},
        );
        final updated = _parseRemoteUser(data is Map ? data['user'] : null);
        if (updated == null) return false;
        _replaceRemoteUser(updated);
        final localUsers = _readUsers();
        final record = localUsers[normalized];
        if (record is Map<String, dynamic>) {
          record['role'] = role.name;
          localUsers[normalized] = record;
          await _writeUsers(localUsers);
        }
        notifyListeners();
        return true;
      } on ApiException {
        return false;
      }
    }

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

  /// Deletes another account; the signed-in user and the last admin cannot be
  /// removed.
  Future<bool> deleteUser(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized == _currentEmail) return false;

    final client = api;
    if (client != null) {
      final target = _findRemoteUser(normalized);
      final id = target?.id;
      if (id == null) return false;
      try {
        await client.delete('/users/$id');
        _remoteUsers = _remoteUsers
            ?.where((user) => user.email != normalized)
            .toList(growable: false);
        final localUsers = _readUsers();
        if (localUsers.remove(normalized) != null) {
          await _writeUsers(localUsers);
        }
        notifyListeners();
        return true;
      } on ApiException {
        return false;
      }
    }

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

    final client = api;
    if (client != null) {
      try {
        final data = await client.post(
          '/auth/register',
          authenticated: false,
          body: {
            'email': normalized,
            'password': password,
            'confirmPassword': confirmPassword,
          },
        );
        if (data is Map) {
          final recoveryCode = data['recoveryCode'] as String?;
          final stored = await _storeRemoteSession(
            data,
            password: password,
            recoveryCode: recoveryCode,
          );
          if (stored) {
            return AuthResult.success(recoveryCode: recoveryCode);
          }
        }
        return const AuthResult.failure(AuthError.serverUnavailable);
      } on ApiException catch (error) {
        if (!error.isNetwork) {
          return AuthResult.failure(_authErrorFor(error));
        }
        // Server unreachable: fall back to an on-device account.
      }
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

    final client = api;
    if (client != null) {
      try {
        final data = await client.post(
          '/auth/login',
          authenticated: false,
          body: {'email': normalized, 'password': password},
        );
        if (data is Map &&
            await _storeRemoteSession(data, password: password)) {
          return const AuthResult.success();
        }
        return const AuthResult.failure(AuthError.serverUnavailable);
      } on ApiException catch (error) {
        if (!error.isNetwork) {
          return AuthResult.failure(_authErrorFor(error));
        }
        // Server unreachable: verify against the cached local hash.
      }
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
    final client = api;
    final refreshToken = client?.refreshToken;
    if (client != null) {
      if (refreshToken != null) {
        try {
          await client.post(
            '/auth/logout',
            authenticated: false,
            body: {'refreshToken': refreshToken},
          );
        } on ApiException {
          // Best effort: local sign-out must still succeed offline.
        }
      }
      await client.clearTokens();
      _remoteUsers = null;
    }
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

    final client = api;
    if (client != null && client.hasSession) {
      try {
        final data = await client.post(
          '/auth/change-password',
          body: {
            'currentPassword': currentPassword,
            'newPassword': newPassword,
            'confirmNewPassword': confirmNewPassword,
          },
        );
        if (data is Map &&
            await _storeRemoteSession(data, password: newPassword)) {
          return const AuthResult.success();
        }
        return const AuthResult.failure(AuthError.serverUnavailable);
      } on ApiException catch (error) {
        if (!error.isNetwork) {
          return AuthResult.failure(_authErrorFor(error));
        }
        // Offline: update the cached on-device credential below.
      }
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

    final client = api;
    if (client != null) {
      try {
        final data = await client.post(
          '/auth/reset-password',
          authenticated: false,
          body: {
            'email': normalized,
            'recoveryCode': recoveryCode,
            'newPassword': newPassword,
            'confirmNewPassword': confirmNewPassword,
          },
        );
        if (data is Map) {
          final nextCode = data['recoveryCode'] as String?;
          final users = _readUsers();
          final existing = users[normalized];
          final role = _roleFromName(
            existing is Map<String, dynamic> ? existing['role'] : null,
          );
          await _cacheLocalAccount(
            email: normalized,
            password: newPassword,
            role: role,
            recoveryCode: nextCode,
          );
          return AuthResult.success(recoveryCode: nextCode);
        }
        return const AuthResult.failure(AuthError.serverUnavailable);
      } on ApiException catch (error) {
        if (!error.isNetwork) {
          return AuthResult.failure(_authErrorFor(error));
        }
        // Offline: try the cached recovery hash below.
      }
    }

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

  // ---------------------------------------------------------------------
  // Cloud session helpers
  // ---------------------------------------------------------------------

  /// Persists server tokens, caches the account locally for offline sign-in
  /// and marks the user as signed in.
  Future<bool> _storeRemoteSession(
    Map<dynamic, dynamic> data, {
    String? password,
    String? recoveryCode,
  }) async {
    final user = data['user'];
    if (user is! Map) return false;
    final email = user['email'];
    if (email is! String || email.trim().isEmpty) return false;
    final role = _roleFromName(user['role']);
    final accessToken = data['accessToken'];
    final refreshToken = data['refreshToken'];
    if (accessToken is String && refreshToken is String) {
      await api?.setTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
    await _cacheLocalAccount(
      email: email,
      password: password,
      role: role,
      recoveryCode: recoveryCode,
      createdAt: DateTime.tryParse(user['createdAt'] as String? ?? ''),
    );
    await _setSession(email.trim().toLowerCase());
    return true;
  }

  Future<void> _cacheLocalAccount({
    required String email,
    required UserRole role,
    String? password,
    String? recoveryCode,
    DateTime? createdAt,
  }) async {
    final normalized = email.trim().toLowerCase();
    final users = _readUsers();
    final existing = users[normalized];
    final existingRecord = existing is Map<String, dynamic> ? existing : null;
    final record = <String, dynamic>{
      ...?existingRecord,
      'createdAt':
          existingRecord?['createdAt'] ??
          (createdAt ?? DateTime.now()).toUtc().toIso8601String(),
      'role': role.name,
    };
    if (password != null) {
      final salt = _generateSalt();
      record['salt'] = base64Encode(salt);
      record['hash'] = base64Encode(_hashPassword(password, salt, iterations));
      record['iterations'] = iterations;
      if (recoveryCode != null) {
        final recoverySalt = _generateSalt();
        record['recoverySalt'] = base64Encode(recoverySalt);
        record['recoveryHash'] = base64Encode(
          _hashPassword(
            _normalizeRecovery(recoveryCode),
            recoverySalt,
            iterations,
          ),
        );
      } else {
        record.remove('recoverySalt');
        record.remove('recoveryHash');
      }
    }
    users[normalized] = record;
    await _writeUsers(users);
  }

  LocalUser? _parseRemoteUser(Object? value) {
    if (value is! Map) return null;
    final email = value['email'];
    if (email is! String || email.trim().isEmpty) return null;
    final rawId = value['id'];
    return LocalUser(
      id: rawId is String && rawId.isNotEmpty ? rawId : null,
      email: email.trim().toLowerCase(),
      role: _roleFromName(value['role']),
      createdAt: DateTime.tryParse(value['createdAt'] as String? ?? ''),
    );
  }

  LocalUser? _findRemoteUser(String email) {
    final remote = _remoteUsers;
    if (remote == null) return null;
    for (final user in remote) {
      if (user.email == email) return user;
    }
    return null;
  }

  void _replaceRemoteUser(LocalUser updated) {
    final remote = _remoteUsers;
    if (remote == null) return;
    final next = <LocalUser>[];
    var replaced = false;
    for (final user in remote) {
      if (user.email == updated.email) {
        next.add(updated);
        replaced = true;
      } else {
        next.add(user);
      }
    }
    if (!replaced) next.add(updated);
    next.sort((a, b) => a.email.compareTo(b.email));
    _remoteUsers = List<LocalUser>.unmodifiable(next);
  }

  static UserRole _roleFromName(Object? name) =>
      name == 'admin' ? UserRole.admin : UserRole.learner;

  static AuthError _authErrorFor(ApiException error) {
    switch (error.code) {
      case 'EMAIL_REQUIRED':
        return AuthError.emailRequired;
      case 'INVALID_EMAIL':
        return AuthError.invalidEmail;
      case 'WEAK_PASSWORD':
        return AuthError.weakPassword;
      case 'PASSWORDS_DO_NOT_MATCH':
        return AuthError.passwordsDoNotMatch;
      case 'EMAIL_IN_USE':
        return AuthError.emailInUse;
      case 'MISSING_CREDENTIALS':
        return AuthError.missingCredentials;
      case 'INVALID_CREDENTIALS':
        return AuthError.invalidCredentials;
      case 'UNAUTHORIZED':
      case 'TOKEN_EXPIRED':
      case 'INVALID_TOKEN':
      case 'TOKEN_REVOKED':
        return AuthError.notSignedIn;
      case 'ACCOUNT_NOT_FOUND':
      case 'USER_NOT_FOUND':
        return AuthError.accountNotFound;
      case 'CURRENT_PASSWORD_INCORRECT':
        return AuthError.currentPasswordIncorrect;
      case 'NEW_PASSWORD_WEAK':
        return AuthError.newPasswordWeak;
      case 'NEW_PASSWORD_SAME':
        return AuthError.newPasswordSame;
      case 'INVALID_RECOVERY':
        return AuthError.invalidRecovery;
      case 'RATE_LIMITED':
        return AuthError.rateLimited;
      default:
        return AuthError.serverUnavailable;
    }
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

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/services/auth_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<AuthService> buildService() async {
    final prefs = await SharedPreferences.getInstance();
    return AuthService(prefs, iterations: 500);
  }

  test('register stores a salted hash, not the plain password', () async {
    final auth = await buildService();
    final result = await auth.register(
      email: 'User@Example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );

    expect(result.ok, isTrue);
    expect(result.recoveryCode, isNotNull);
    expect(auth.isLoggedIn, isTrue);
    expect(auth.currentEmail, 'user@example.com');

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString('licensia.auth.users')!;
    expect(stored.contains('Str0ng!Pass'), isFalse);

    final users = jsonDecode(stored) as Map<String, dynamic>;
    final record = users['user@example.com'] as Map<String, dynamic>;
    expect(record['salt'], isNotNull);
    expect(record['hash'], isNot(record['salt']));
    expect(
      record.keys,
      containsAll([
        'salt',
        'hash',
        'iterations',
        'recoverySalt',
        'recoveryHash',
      ]),
    );
  });

  test('registration validates email, strength, confirmation and duplicates',
      () async {
    final auth = await buildService();

    expect(
      (await auth.register(
        email: 'not-an-email',
        password: 'Str0ng!Pass',
        confirmPassword: 'Str0ng!Pass',
      ))
          .ok,
      isFalse,
    );
    expect(
      (await auth.register(
        email: 'a@b.com',
        password: 'weakpass',
        confirmPassword: 'weakpass',
      ))
          .ok,
      isFalse,
    );
    expect(
      (await auth.register(
        email: 'a@b.com',
        password: 'Str0ng!Pass',
        confirmPassword: 'Str0ng!Pass2',
      ))
          .ok,
      isFalse,
    );
    expect(auth.isLoggedIn, isFalse);

    final first = await auth.register(
      email: 'a@b.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    expect(first.ok, isTrue);
    await auth.logout();

    final duplicate = await auth.register(
      email: 'A@B.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    expect(duplicate.ok, isFalse);
    expect(auth.isLoggedIn, isFalse);
  });

  test('login, logout and change password flow', () async {
    final auth = await buildService();
    await auth.register(
      email: 'user@example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    await auth.logout();
    expect(auth.isLoggedIn, isFalse);

    final bad = await auth.login(
      email: 'user@example.com',
      password: 'WrongPass!1',
    );
    expect(bad.ok, isFalse);
    expect(auth.isLoggedIn, isFalse);

    final good = await auth.login(
      email: 'USER@example.com',
      password: 'Str0ng!Pass',
    );
    expect(good.ok, isTrue);
    expect(auth.isLoggedIn, isTrue);

    final wrongCurrent = await auth.changePassword(
      currentPassword: 'Nope!1234',
      newPassword: 'NewStr0ng!Pass',
      confirmNewPassword: 'NewStr0ng!Pass',
    );
    expect(wrongCurrent.ok, isFalse);

    final changed = await auth.changePassword(
      currentPassword: 'Str0ng!Pass',
      newPassword: 'NewStr0ng!Pass',
      confirmNewPassword: 'NewStr0ng!Pass',
    );
    expect(changed.ok, isTrue);

    await auth.logout();
    expect(
      (await auth.login(email: 'user@example.com', password: 'Str0ng!Pass')).ok,
      isFalse,
    );
    expect(
      (await auth.login(
        email: 'user@example.com',
        password: 'NewStr0ng!Pass',
      ))
          .ok,
      isTrue,
    );
  });

  test('password reset requires the recovery code', () async {
    final auth = await buildService();
    final registration = await auth.register(
      email: 'reset@example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );
    final code = registration.recoveryCode!;
    await auth.logout();

    final wrong = await auth.resetPassword(
      email: 'reset@example.com',
      recoveryCode: 'AAAA-AAAA-AAAA',
      newPassword: 'NewStr0ng!Pass',
      confirmNewPassword: 'NewStr0ng!Pass',
    );
    expect(wrong.ok, isFalse);

    final ok = await auth.resetPassword(
      email: 'reset@example.com',
      recoveryCode: code.toLowerCase(),
      newPassword: 'NewStr0ng!Pass',
      confirmNewPassword: 'NewStr0ng!Pass',
    );
    expect(ok.ok, isTrue);

    expect(
      (await auth.login(
        email: 'reset@example.com',
        password: 'Str0ng!Pass',
      ))
          .ok,
      isFalse,
    );
    expect(
      (await auth.login(
        email: 'reset@example.com',
        password: 'NewStr0ng!Pass',
      ))
          .ok,
      isTrue,
    );
  });

  test('account and session persist across service instances', () async {
    final auth = await buildService();
    await auth.register(
      email: 'persist@example.com',
      password: 'Str0ng!Pass',
      confirmPassword: 'Str0ng!Pass',
    );

    final prefs = await SharedPreferences.getInstance();
    final restored = AuthService(prefs, iterations: 500);
    expect(restored.isLoggedIn, isTrue);
    expect(restored.currentEmail, 'persist@example.com');

    await restored.logout();
    final afterLogout = AuthService(prefs, iterations: 500);
    expect(afterLogout.isLoggedIn, isFalse);
    expect(
      (await afterLogout.login(
        email: 'persist@example.com',
        password: 'Str0ng!Pass',
      ))
          .ok,
      isTrue,
    );
  });
}

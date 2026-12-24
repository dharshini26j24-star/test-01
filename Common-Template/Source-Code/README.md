# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

## Backend and cloud sync

The app is offline-first and works without a backend. When the REST API in
[`../backend`](../backend/README.md) is reachable, accounts, sessions,
curriculum content, libraries, progress and feedback are synchronised with
MongoDB through `/api/v1`.

The API base URL is compiled in with `--dart-define`:

```powershell
# Web (start the backend first and keep port 8080 in CORS_ORIGINS)
flutter run -d chrome --web-port=8080 --dart-define=LICENSIA_API_URL=http://localhost:4000/api/v1

# Android emulator (10.0.2.2 reaches the host machine)
flutter run --dart-define=LICENSIA_API_URL=http://10.0.2.2:4000/api/v1

# Physical device: use the host's LAN address
flutter run --dart-define=LICENSIA_API_URL=http://192.168.1.20:4000/api/v1

# Production
flutter build web --dart-define=LICENSIA_API_URL=https://api.example.com/api/v1
```

The default is `http://localhost:4000/api/v1` on web/desktop and
`http://10.0.2.2:4000/api/v1` on Android. Pass
`--dart-define=LICENSIA_API_URL=off` to force the purely on-device mode.
Debug and profile Android builds allow cleartext HTTP for local development;
release builds keep Android's secure default, so use an HTTPS API URL there.

### How the integration works

- `AuthService` calls the REST endpoints when an `ApiClient` is configured.
  Passwords are verified by the backend against bcrypt hashes and the session
  uses a short-lived JWT access token plus a rotating refresh token. Account
  details and a locally derived PBKDF2 hash are cached so the same credentials
  keep working when the device is offline; when the server rejects input the
  server's error is shown and no local account is created.
- `ApiClient` persists the tokens in `SharedPreferences`, attaches
  `Authorization: Bearer ...`, refreshes an expired access token once (shared
  between concurrent requests) and converts errors into typed `ApiException`s.
- `CloudSync` pulls public content at start-up and, after sign-in, pushes
  pending offline edits before pulling the learner's library, progress and
  feedback. Administrators also refresh the account list. Signing out of a
  cloud session clears the cached per-user data so another account cannot
  inherit it. Network failures never discard local data; edits stay queued
  until the next successful sync.
- The admin panel has a sync action (cloud mode only) and refreshes accounts,
  content and feedback when opened. Reset-password shows the newly rotated
  recovery code when the server returns one.
- Feedback submitted offline is uploaded on the next sync and replaced by its
  server copy.

### Tests

```powershell
flutter analyze
flutter test
flutter build web
```

Tests never require a live backend: cloud behaviour is verified with an
in-memory `MockClient` from `package:http/testing.dart`, while the backend
integration tests use `mongodb-memory-server`.

import 'dart:async';

import 'api_client.dart';
import 'auth_service.dart';
import 'content_service.dart';
import 'feedback_service.dart';
import 'library_service.dart';
import 'progress_service.dart';

/// Coordinates offline-first storage with the LICENSIA REST API.
///
/// When an account signs in on a server-backed session, published content and
/// the learner's library, progress and feedback are pulled from the backend
/// (or pushed first when local edits are pending). Signing out of a cloud
/// session clears the cached per-user data so the next account on the same
/// device cannot inherit or upload another learner's changes.
///
/// Without an [api] client this class does nothing, which keeps purely local
/// installations and existing tests unaffected.
class CloudSync {
  CloudSync({
    required this.auth,
    required this.content,
    required this.library,
    required this.progress,
    required this.feedback,
    this.api,
  });

  final AuthService auth;
  final ContentService content;
  final LibraryService library;
  final ProgressService progress;
  final FeedbackService feedback;
  final ApiClient? api;

  bool _started = false;
  bool _syncing = false;
  Future<void>? _inFlight;
  String? _activeEmail;
  bool _activeIsCloud = false;

  /// Whether cloud synchronisation is configured for this installation.
  bool get isEnabled => api != null;

  /// True while a background sync is running.
  bool get isSyncing => _syncing;

  /// Starts listening for sign-in/sign-out and pulls public content once.
  void start() {
    if (_started) return;
    _started = true;
    auth.addListener(_handleAuthChanged);
    _handleAuthChanged();
    unawaited(content.syncFromCloud());
  }

  /// Stops listening and closes the HTTP client if it is owned here.
  void dispose() {
    if (_started) {
      auth.removeListener(_handleAuthChanged);
      _started = false;
    }
    api?.dispose();
  }

  void _handleAuthChanged() {
    final email = auth.currentEmail;
    final hasServerSession = api?.hasSession ?? false;

    if (email == null) {
      final wasCloud = _activeIsCloud;
      _activeEmail = null;
      _activeIsCloud = false;
      if (wasCloud) {
        // Clear in-memory state synchronously so a quick re-login as another
        // account never sees or uploads the previous learner's data.
        unawaited(library.reset());
        unawaited(progress.reset());
        unawaited(feedback.reset());
      }
      return;
    }

    if (hasServerSession && (email != _activeEmail || !_activeIsCloud)) {
      _activeEmail = email;
      _activeIsCloud = true;
      unawaited(syncNow());
    }
  }

  /// Synchronises content and the signed-in account's data with the backend.
  ///
  /// Concurrent calls share the same in-flight future. A failure in one step
  /// does not discard local data; remaining steps still run best-effort.
  Future<void> syncNow() {
    final existing = _inFlight;
    if (existing != null) return existing;
    final future = _runSync().whenComplete(() => _inFlight = null);
    _inFlight = future;
    return future;
  }

  bool _isStillActive(String email) =>
      auth.currentEmail == email && (api?.hasSession ?? false);

  Future<void> _runSync() async {
    final client = api;
    final email = _activeEmail;
    if (client == null || email == null || !client.hasSession) return;
    _syncing = true;
    try {
      await content.syncFromCloud();
      if (!_isStillActive(email)) return;
      await library.syncFromCloud();
      if (!_isStillActive(email)) return;
      await progress.syncFromCloud();
      if (!_isStillActive(email)) return;
      await feedback.syncFromCloud();
      if (!_isStillActive(email)) return;
      if (auth.isAdmin) {
        await auth.refreshUsers();
      }
    } finally {
      _syncing = false;
    }
  }
}

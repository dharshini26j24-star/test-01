import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_content.dart';
import 'api_client.dart';

/// Stores lesson bookmarks, offline-saved lessons, last reading position and
/// per-lesson reading progress.
///
/// In cloud mode changes are cached locally first and then pushed to
/// `PUT /library` for the signed-in account. When the server is unreachable
/// the local cache keeps working and pending changes are flushed on the next
/// successful sync.
class LibraryService extends ChangeNotifier {
  LibraryService([this._prefs, DateTime Function()? clock, this._api])
    : _clock = clock ?? DateTime.now {
    _load();
  }

  static const String storageKey = 'licensia.library';
  static const String pendingPushKey = 'licensia.library.dirty';
  static const int _maxRecentActivity = 30;

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final ApiClient? _api;
  final Set<String> _bookmarkedLessonIds = <String>{};
  final Set<String> _offlineLessonIds = <String>{};
  final Map<String, double> _readingProgress = <String, double>{};
  final Map<String, DateTime> _lastOpened = <String, DateTime>{};
  String? _lastReadLessonId;
  bool _dirty = false;
  Future<void>? _flushFuture;

  Set<String> get bookmarkedLessonIds =>
      Set<String>.unmodifiable(_bookmarkedLessonIds);

  int get bookmarkCount => _bookmarkedLessonIds.length;

  bool isBookmarked(String lessonId) => _bookmarkedLessonIds.contains(lessonId);

  Set<String> get offlineLessonIds =>
      Set<String>.unmodifiable(_offlineLessonIds);

  int get offlineCount => _offlineLessonIds.length;

  bool isSavedOffline(String lessonId) => _offlineLessonIds.contains(lessonId);

  double readingProgressFor(String lessonId) => _readingProgress[lessonId] ?? 0;

  bool hasReadingProgress(String lessonId) {
    final progress = _readingProgress[lessonId];
    return progress != null && progress > 0;
  }

  DateTime? lastOpenedFor(String lessonId) => _lastOpened[lessonId];

  /// True when local changes have not yet been accepted by the backend.
  bool get hasPendingCloudChanges => _dirty;

  String? get lastReadLessonId {
    final id = _lastReadLessonId;
    if (id == null || moduleForLesson(id) == null) return null;
    return id;
  }

  /// Lessons with saved offline copies, most recently opened first.
  List<String> get offlineLessonsSorted {
    final ids = _offlineLessonIds.toList();
    ids.sort((a, b) {
      final aDate = _lastOpened[a];
      final bDate = _lastOpened[b];
      if (aDate != null && bDate != null) return bDate.compareTo(aDate);
      if (aDate != null) return -1;
      if (bDate != null) return 1;
      return a.compareTo(b);
    });
    return List<String>.unmodifiable(ids);
  }

  /// Bookmarked lessons, most recently opened first.
  List<String> get bookmarkedLessonsSorted {
    final ids = _bookmarkedLessonIds.toList();
    ids.sort((a, b) {
      final aDate = _lastOpened[a];
      final bDate = _lastOpened[b];
      if (aDate != null && bDate != null) return bDate.compareTo(aDate);
      if (aDate != null) return -1;
      if (bDate != null) return 1;
      return a.compareTo(b);
    });
    return List<String>.unmodifiable(ids);
  }

  bool _isKnownLesson(String lessonId) => moduleForLesson(lessonId) != null;

  Future<void> setBookmarked(String lessonId, bool bookmarked) async {
    if (!_isKnownLesson(lessonId)) return;
    final changed = bookmarked
        ? _bookmarkedLessonIds.add(lessonId)
        : _bookmarkedLessonIds.remove(lessonId);
    if (!changed) return;
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  Future<void> toggleBookmark(String lessonId) =>
      setBookmarked(lessonId, !isBookmarked(lessonId));

  Future<void> setSavedOffline(String lessonId, bool saved) async {
    if (!_isKnownLesson(lessonId)) return;
    final changed = saved
        ? _offlineLessonIds.add(lessonId)
        : _offlineLessonIds.remove(lessonId);
    if (!changed) return;
    if (saved) _recordOpen(lessonId);
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  Future<void> toggleSavedOffline(String lessonId) =>
      setSavedOffline(lessonId, !isSavedOffline(lessonId));

  /// Records that a lesson was opened and sets it as "continue reading".
  Future<void> markOpened(String lessonId) async {
    if (!_isKnownLesson(lessonId)) return;
    _recordOpen(lessonId);
    _trimRecent();
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  /// Persists a reading position between 0.0 and 1.0.
  Future<void> saveReadingProgress(String lessonId, double progress) async {
    if (!_isKnownLesson(lessonId)) return;
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final previous = _readingProgress[lessonId];
    if (previous != null && (previous - clamped).abs() < 0.005) return;
    _readingProgress[lessonId] = clamped;
    _lastReadLessonId = lessonId;
    _recordOpen(lessonId);
    _trimRecent();
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  /// Removes bookmark, offline copy and reading position for one lesson.
  Future<void> removeLessonData(String lessonId) async {
    final removedBookmark = _bookmarkedLessonIds.remove(lessonId);
    final removedOffline = _offlineLessonIds.remove(lessonId);
    final removedProgress = _readingProgress.remove(lessonId);
    final removedOpened = _lastOpened.remove(lessonId);
    final removedCurrent = _lastReadLessonId == lessonId;
    if (removedCurrent) {
      _lastReadLessonId = _mostRecentOpen();
    }
    if (!removedBookmark &&
        !removedOffline &&
        removedProgress == null &&
        !removedCurrent &&
        removedOpened == null) {
      return;
    }
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  /// Clears cached library data on this device without touching the server.
  Future<void> reset() async {
    _bookmarkedLessonIds.clear();
    _offlineLessonIds.clear();
    _readingProgress.clear();
    _lastOpened.clear();
    _lastReadLessonId = null;
    _dirty = false;
    notifyListeners();
    await _prefs?.remove(storageKey);
    await _prefs?.setBool(pendingPushKey, false);
  }

  /// Pushes pending local changes to `PUT /library` when signed in.
  Future<void> flushPendingChanges() async {
    final api = _api;
    if (api == null || !_dirty || !api.hasSession) return;
    final existing = _flushFuture;
    if (existing != null) return existing;
    final future = _doFlush(api).whenComplete(() => _flushFuture = null);
    _flushFuture = future;
    return future;
  }

  Future<void> _doFlush(ApiClient api) async {
    while (_dirty && api.hasSession) {
      final body = _toJson();
      final sent = jsonEncode(body);
      try {
        await api.put('/library', body: body);
      } on ApiException {
        return;
      }
      if (jsonEncode(_toJson()) == sent) {
        _dirty = false;
        await _prefs?.setBool(pendingPushKey, false);
      }
    }
  }

  /// Synchronises with the backend for the signed-in user.
  ///
  /// Pending local edits are pushed first; otherwise the remote document
  /// replaces the local cache. Network failures leave local data untouched and
  /// return `false`.
  Future<bool> syncFromCloud() async {
    final api = _api;
    if (api == null || !api.hasSession) return false;
    if (_dirty) {
      await flushPendingChanges();
      if (_dirty) return false;
    }
    final dynamic data;
    try {
      data = await api.get('/library');
    } on ApiException {
      return false;
    }
    if (data is! Map) return false;
    // The session may have ended while the request was in flight.
    if (!api.hasSession) return false;
    _applyRemote(data);
    _dirty = false;
    await _prefs?.setBool(pendingPushKey, false);
    notifyListeners();
    await _save();
    return true;
  }

  void _applyRemote(Map<dynamic, dynamic> data) {
    _bookmarkedLessonIds.clear();
    _offlineLessonIds.clear();
    _readingProgress.clear();
    _lastOpened.clear();
    _lastReadLessonId = null;

    final bookmarks = data['bookmarks'];
    if (bookmarks is List) {
      for (final id in bookmarks) {
        if (id is String && _isKnownLesson(id)) {
          _bookmarkedLessonIds.add(id);
        }
      }
    }

    final offline = data['offline'];
    if (offline is List) {
      for (final id in offline) {
        if (id is String && _isKnownLesson(id)) {
          _offlineLessonIds.add(id);
        }
      }
    }

    final progress = data['readingProgress'];
    if (progress is Map) {
      for (final entry in progress.entries) {
        final id = entry.key;
        final value = entry.value;
        if (id is String &&
            value is num &&
            _isKnownLesson(id) &&
            value.isFinite) {
          _readingProgress[id] = value.toDouble().clamp(0.0, 1.0);
        }
      }
    }

    final lastOpened = data['lastOpened'];
    if (lastOpened is Map) {
      for (final entry in lastOpened.entries) {
        final id = entry.key;
        final value = entry.value;
        if (id is String && value is String && _isKnownLesson(id)) {
          final parsed = DateTime.tryParse(value);
          if (parsed != null) _lastOpened[id] = parsed;
        }
      }
    }

    final lastRead = data['lastReadLessonId'];
    if (lastRead is String && _isKnownLesson(lastRead)) {
      _lastReadLessonId = lastRead;
    } else {
      _lastReadLessonId = _mostRecentOpen();
    }
    _trimRecent();
  }

  Future<void> _markDirtyAndPush() async {
    final api = _api;
    if (api == null) return;
    // Remember edits even while signed out or offline so the next cloud sync
    // pushes them before pulling remote data.
    _dirty = true;
    await _prefs?.setBool(pendingPushKey, true);
    if (api.hasSession) unawaited(flushPendingChanges());
  }

  void _recordOpen(String lessonId) {
    _lastOpened[lessonId] = _clock();
    _lastReadLessonId = lessonId;
  }

  void _trimRecent() {
    if (_lastOpened.length <= _maxRecentActivity) return;
    final entries = _lastOpened.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final keep = entries
        .skip(entries.length - _maxRecentActivity)
        .map((entry) => entry.key)
        .toSet();
    _lastOpened.removeWhere((id, _) => !keep.contains(id));
  }

  String? _mostRecentOpen() {
    String? latestId;
    DateTime? latest;
    for (final entry in _lastOpened.entries) {
      if (!_isKnownLesson(entry.key)) continue;
      if (latest == null || entry.value.isAfter(latest)) {
        latest = entry.value;
        latestId = entry.key;
      }
    }
    return latestId;
  }

  Map<String, dynamic> _toJson() {
    final bookmarks = _bookmarkedLessonIds.toList()..sort();
    final offline = _offlineLessonIds.toList()..sort();
    final progressKeys = _readingProgress.keys.toList()..sort();
    final openedKeys = _lastOpened.keys.toList()..sort();
    return {
      'bookmarks': bookmarks,
      'offline': offline,
      'readingProgress': {
        for (final key in progressKeys) key: _readingProgress[key],
      },
      'lastOpened': {
        for (final key in openedKeys) key: _lastOpened[key]!.toIso8601String(),
      },
      'lastReadLessonId': _lastReadLessonId,
    };
  }

  Future<void> _save() async {
    await _prefs?.setString(storageKey, jsonEncode(_toJson()));
  }

  void _load() {
    _dirty = _prefs?.getBool(pendingPushKey) ?? false;
    final raw = _prefs?.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final bookmarks = decoded['bookmarks'];
      if (bookmarks is List) {
        for (final id in bookmarks) {
          if (id is String && _isKnownLesson(id)) {
            _bookmarkedLessonIds.add(id);
          }
        }
      }

      final offline = decoded['offline'];
      if (offline is List) {
        for (final id in offline) {
          if (id is String && _isKnownLesson(id)) {
            _offlineLessonIds.add(id);
          }
        }
      }

      final progress = decoded['readingProgress'];
      if (progress is Map) {
        for (final entry in progress.entries) {
          final id = entry.key;
          final value = entry.value;
          if (id is String &&
              value is num &&
              _isKnownLesson(id) &&
              value.isFinite) {
            _readingProgress[id] = value.toDouble().clamp(0.0, 1.0);
          }
        }
      }

      final lastOpened = decoded['lastOpened'];
      if (lastOpened is Map) {
        for (final entry in lastOpened.entries) {
          final id = entry.key;
          final value = entry.value;
          if (id is String && value is String && _isKnownLesson(id)) {
            final parsed = DateTime.tryParse(value);
            if (parsed != null) _lastOpened[id] = parsed;
          }
        }
      }

      final lastRead = decoded['lastReadLessonId'];
      if (lastRead is String && _isKnownLesson(lastRead)) {
        _lastReadLessonId = lastRead;
      }
    } catch (_) {
      // Corrupt library data is treated as empty rather than crashing.
    }
  }
}

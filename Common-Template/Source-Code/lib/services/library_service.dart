import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_content.dart';

/// Stores lesson bookmarks, offline-saved lessons, last reading position and
/// per-lesson reading progress on the device.
class LibraryService extends ChangeNotifier {
  LibraryService([this._prefs, DateTime Function()? clock])
    : _clock = clock ?? DateTime.now {
    _load();
  }

  static const String storageKey = 'licensia.library';
  static const int _maxRecentActivity = 30;

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final Set<String> _bookmarkedLessonIds = <String>{};
  final Set<String> _offlineLessonIds = <String>{};
  final Map<String, double> _readingProgress = <String, double>{};
  final Map<String, DateTime> _lastOpened = <String, DateTime>{};
  String? _lastReadLessonId;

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
  }

  Future<void> reset() async {
    _bookmarkedLessonIds.clear();
    _offlineLessonIds.clear();
    _readingProgress.clear();
    _lastOpened.clear();
    _lastReadLessonId = null;
    notifyListeners();
    await _prefs?.remove(storageKey);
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

  Future<void> _save() async {
    await _prefs?.setString(
      storageKey,
      jsonEncode({
        'bookmarks': _bookmarkedLessonIds.toList()..sort(),
        'offline': _offlineLessonIds.toList()..sort(),
        'readingProgress': _readingProgress,
        'lastOpened': {
          for (final entry in _lastOpened.entries)
            entry.key: entry.value.toIso8601String(),
        },
        'lastReadLessonId': _lastReadLessonId,
      }),
    );
  }

  void _load() {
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

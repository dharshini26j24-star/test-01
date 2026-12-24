import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_content.dart';
import '../models/assessment.dart';
import '../models/learning.dart';
import 'api_client.dart';

/// Tracks reviewed topics, completed lessons and daily learning activity for
/// the dashboard.
///
/// Dates are stored as local calendar days (`yyyy-MM-dd`) so streaks are based
/// on the user's day, not UTC midnight. In cloud mode changes are cached
/// locally and synchronised with `PUT /progress` for the signed-in account.
class ProgressService extends ChangeNotifier {
  ProgressService([this._prefs, DateTime Function()? clock, this._api])
    : _clock = clock ?? DateTime.now {
    _load();
  }

  static const String storageKey = 'licensia.progress';
  static const String pendingPushKey = 'licensia.progress.dirty';
  static const int _maxActiveDates = 730;

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final ApiClient? _api;
  final Set<AssessmentTopic> _completedTopics = <AssessmentTopic>{};
  final Set<String> _completedLessons = <String>{};
  final Map<String, DateTime> _lessonCompletedAt = <String, DateTime>{};
  final Set<String> _activeDates = <String>{};
  bool _dirty = false;
  Future<void>? _flushFuture;

  Set<AssessmentTopic> get completedTopics =>
      Set<AssessmentTopic>.unmodifiable(_completedTopics);

  int get completedCount => _completedTopics.length;

  int get totalTopics => AssessmentTopic.values.length;

  bool isTopicCompleted(AssessmentTopic topic) =>
      _completedTopics.contains(topic);

  Set<String> get completedLessons =>
      Set<String>.unmodifiable(_completedLessons);

  int get completedLessonCount => _completedLessons.length;

  int get totalLessons => kAllLessons.length;

  bool isLessonCompleted(String lessonId) =>
      _completedLessons.contains(lessonId);

  /// When a lesson was marked complete, if recorded.
  DateTime? lessonCompletedAt(String lessonId) => _lessonCompletedAt[lessonId];

  /// True when local changes have not yet been accepted by the backend.
  bool get hasPendingCloudChanges => _dirty;

  /// Most recently completed lessons first, limited to [limit] entries.
  List<String> recentlyCompletedLessons({int limit = 5}) {
    final ids = _completedLessons.toList();
    ids.sort((a, b) {
      final aDate = _lessonCompletedAt[a];
      final bDate = _lessonCompletedAt[b];
      if (aDate != null && bDate != null) return bDate.compareTo(aDate);
      if (aDate != null) return -1;
      if (bDate != null) return 1;
      return a.compareTo(b);
    });
    if (ids.length <= limit) return List<String>.unmodifiable(ids);
    return List<String>.unmodifiable(ids.sublist(0, limit));
  }

  /// Fraction of active lessons completed (`completedLessonCount / total`).
  double get lessonCompletionRatio =>
      totalLessons == 0 ? 0 : completedLessonCount / totalLessons;

  int completedLessonsFor(LearningModule module) => module.lessons
      .where((lesson) => _completedLessons.contains(lesson.id))
      .length;

  bool isModuleComplete(LearningModule module) =>
      module.lessons.isNotEmpty &&
      module.lessons.every((lesson) => _completedLessons.contains(lesson.id));

  /// Completing every lesson in a module also marks its assessment topic as
  /// reviewed, so dashboard progress and recommendations stay in sync.
  Future<void> setLessonCompleted(String lessonId, bool completed) async {
    final module = moduleForLesson(lessonId);
    if (module == null) return;

    final changed = completed
        ? _completedLessons.add(lessonId)
        : _completedLessons.remove(lessonId);
    if (completed) {
      _lessonCompletedAt.putIfAbsent(lessonId, _clock);
    } else {
      _lessonCompletedAt.remove(lessonId);
    }
    if (!changed) return;

    if (completed) {
      if (module.topic != null && isModuleComplete(module)) {
        _completedTopics.add(module.topic!);
      }
      _activeDates.add(_dateKey(_today()));
      _trimActiveDates();
    }
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  bool get activeToday => _activeDates.contains(_dateKey(_today()));

  /// Consecutive active days ending today, or yesterday if today has no
  /// activity yet. A gap of a full day resets the current streak to zero.
  int get currentStreak {
    final today = _today();
    var cursor = today;
    if (!_activeDates.contains(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!_activeDates.contains(_dateKey(cursor))) return 0;
    }

    var streak = 0;
    while (_activeDates.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Longest run of consecutive active days ever recorded.
  int get longestStreak {
    if (_activeDates.isEmpty) return 0;
    final dates = _activeDates.map(_parseDateKey).whereType<DateTime>().toList()
      ..sort();
    if (dates.isEmpty) return 0;

    var longest = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }
    return longest;
  }

  Future<void> setTopicCompleted(AssessmentTopic topic, bool completed) async {
    final changed = completed
        ? _completedTopics.add(topic)
        : _completedTopics.remove(topic);
    if (!changed) return;

    if (completed) {
      _activeDates.add(_dateKey(_today()));
      _trimActiveDates();
    }
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  Future<void> recordActivity() async {
    final today = _dateKey(_today());
    if (!_activeDates.add(today)) return;
    _trimActiveDates();
    notifyListeners();
    await _save();
    await _markDirtyAndPush();
  }

  /// Clears cached progress on this device without touching the server.
  Future<void> reset() async {
    _completedTopics.clear();
    _completedLessons.clear();
    _lessonCompletedAt.clear();
    _activeDates.clear();
    _dirty = false;
    notifyListeners();
    await _prefs?.remove(storageKey);
    await _prefs?.setBool(pendingPushKey, false);
  }

  /// Pushes pending local changes to `PUT /progress` when signed in.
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
        await api.put('/progress', body: body);
      } on ApiException {
        return;
      }
      if (jsonEncode(_toJson()) == sent) {
        _dirty = false;
        await _prefs?.setBool(pendingPushKey, false);
      }
    }
  }

  /// Synchronises with the backend for the signed-in user. Returns `true` when
  /// the local cache matches the server; network failures leave local data
  /// untouched and return `false`.
  Future<bool> syncFromCloud() async {
    final api = _api;
    if (api == null || !api.hasSession) return false;
    if (_dirty) {
      await flushPendingChanges();
      if (_dirty) return false;
    }
    final dynamic data;
    try {
      data = await api.get('/progress');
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
    _completedTopics.clear();
    _completedLessons.clear();
    _lessonCompletedAt.clear();
    _activeDates.clear();

    final topics = data['completedTopics'];
    if (topics is List) {
      for (final name in topics) {
        for (final topic in AssessmentTopic.values) {
          if (topic.name == name) _completedTopics.add(topic);
        }
      }
    }

    final lessons = data['completedLessons'];
    if (lessons is List) {
      for (final id in lessons) {
        if (id is String && moduleForLesson(id) != null) {
          _completedLessons.add(id);
        }
      }
    }

    final lessonDates = data['completedLessonDates'];
    if (lessonDates is Map) {
      for (final entry in lessonDates.entries) {
        final id = entry.key;
        final value = entry.value;
        if (id is String && value is String && _completedLessons.contains(id)) {
          final parsed = DateTime.tryParse(value);
          if (parsed != null) _lessonCompletedAt[id] = parsed;
        }
      }
    }

    final dates = data['activeDates'];
    if (dates is List) {
      for (final date in dates) {
        if (date is String && _parseDateKey(date) != null) {
          _activeDates.add(date);
        }
      }
    }
    _trimActiveDates();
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

  Map<String, dynamic> _toJson() {
    final topics = [
      for (final topic in AssessmentTopic.values)
        if (_completedTopics.contains(topic)) topic.name,
    ];
    final lessons = _completedLessons.toList()..sort();
    final dateKeys = _lessonCompletedAt.keys.toList()..sort();
    final dates = _activeDates.toList()..sort();
    return {
      'completedTopics': topics,
      'completedLessons': lessons,
      'completedLessonDates': {
        for (final key in dateKeys)
          key: _lessonCompletedAt[key]!.toIso8601String(),
      },
      'activeDates': dates,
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

      final topics = decoded['completedTopics'];
      if (topics is List) {
        for (final name in topics) {
          for (final topic in AssessmentTopic.values) {
            if (topic.name == name) _completedTopics.add(topic);
          }
        }
      }

      final lessons = decoded['completedLessons'];
      if (lessons is List) {
        for (final id in lessons) {
          if (id is String && moduleForLesson(id) != null) {
            _completedLessons.add(id);
          }
        }
      }

      final lessonDates = decoded['completedLessonDates'];
      if (lessonDates is Map) {
        for (final entry in lessonDates.entries) {
          final id = entry.key;
          final value = entry.value;
          if (id is String &&
              value is String &&
              _completedLessons.contains(id)) {
            final parsed = DateTime.tryParse(value);
            if (parsed != null) _lessonCompletedAt[id] = parsed;
          }
        }
      }

      final dates = decoded['activeDates'];
      if (dates is List) {
        for (final date in dates) {
          if (date is String && _parseDateKey(date) != null) {
            _activeDates.add(date);
          }
        }
      }
      _trimActiveDates();
    } catch (_) {
      // Corrupt data is treated as no progress yet.
    }
  }

  void _trimActiveDates() {
    if (_activeDates.length <= _maxActiveDates) return;
    final sorted = _activeDates.toList()..sort();
    final keep = sorted.sublist(sorted.length - _maxActiveDates);
    _activeDates
      ..clear()
      ..addAll(keep);
  }

  DateTime _today() {
    final now = _clock();
    return DateTime.utc(now.year, now.month, now.day);
  }

  static String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime? _parseDateKey(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }
}

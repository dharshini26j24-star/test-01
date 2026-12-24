import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/feedback.dart';

/// Stores learner feedback locally so the admin panel can triage it offline.
class FeedbackService extends ChangeNotifier {
  FeedbackService([this._prefs, DateTime Function()? clock])
    : _clock = clock ?? DateTime.now {
    _load();
  }

  static const String storageKey = 'licensia.feedback';
  static const int maxMessageLength = 800;
  static const int maxEntries = 200;

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  List<FeedbackEntry> _entries = <FeedbackEntry>[];

  /// Feedback entries, newest first.
  List<FeedbackEntry> get entries {
    final sorted = List<FeedbackEntry>.of(_entries)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<FeedbackEntry>.unmodifiable(sorted);
  }

  int get count => _entries.length;

  int get newCount => _entries
      .where((entry) => entry.status == FeedbackStatus.newFeedback)
      .length;

  int countForStatus(FeedbackStatus status) =>
      _entries.where((entry) => entry.status == status).length;

  List<FeedbackEntry> byStatus(FeedbackStatus? status) {
    final all = entries;
    if (status == null) return all;
    return List<FeedbackEntry>.unmodifiable(
      all.where((entry) => entry.status == status),
    );
  }

  Future<FeedbackEntry?> submit({
    required FeedbackCategory category,
    required String message,
    String? authorEmail,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return null;
    final clipped = trimmed.length > maxMessageLength
        ? trimmed.substring(0, maxMessageLength).trim()
        : trimmed;

    final entry = FeedbackEntry(
      id: 'fb-${_clock().microsecondsSinceEpoch}',
      category: category,
      message: clipped,
      createdAt: _clock(),
      authorEmail: authorEmail?.trim().isEmpty ?? true
          ? null
          : authorEmail!.trim(),
    );
    _entries = <FeedbackEntry>[..._entries, entry];
    if (_entries.length > maxEntries) {
      _entries = _entries.sublist(_entries.length - maxEntries);
    }
    notifyListeners();
    await _save();
    return entry;
  }

  Future<bool> updateStatus(String id, FeedbackStatus status) async {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) return false;
    if (_entries[index].status == status) return true;
    _entries = List<FeedbackEntry>.of(_entries)
      ..[index] = _entries[index].copyWith(status: status);
    notifyListeners();
    await _save();
    return true;
  }

  Future<bool> updateNote(String id, String? note) async {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) return false;
    final trimmed = note?.trim();
    final updated = trimmed == null || trimmed.isEmpty
        ? _entries[index].copyWith(clearAdminNote: true)
        : _entries[index].copyWith(adminNote: trimmed);
    _entries = List<FeedbackEntry>.of(_entries)..[index] = updated;
    notifyListeners();
    await _save();
    return true;
  }

  Future<bool> delete(String id) async {
    final previousLength = _entries.length;
    _entries = _entries.where((entry) => entry.id != id).toList();
    if (_entries.length == previousLength) return false;
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> reset() async {
    _entries = <FeedbackEntry>[];
    notifyListeners();
    await _prefs?.remove(storageKey);
  }

  Future<void> _save() async {
    await _prefs?.setString(
      storageKey,
      jsonEncode(_entries.map((entry) => entry.toJson()).toList()),
    );
  }

  void _load() {
    final raw = _prefs?.getString(storageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final loaded = <FeedbackEntry>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final entry = FeedbackEntry.fromJson(item);
          if (entry != null) loaded.add(entry);
        }
      }
      if (loaded.length > maxEntries) {
        loaded.removeRange(0, loaded.length - maxEntries);
      }
      _entries = loaded;
    } catch (_) {
      // Corrupt feedback data is ignored rather than blocking the app.
    }
  }
}

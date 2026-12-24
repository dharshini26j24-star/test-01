import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/feedback.dart';
import 'api_client.dart';

/// Stores learner feedback locally and, in cloud mode, synchronises it with
/// the backend so administrators can triage it.
///
/// Feedback submitted while offline is kept with a local `fb-` identifier and
/// remains visible on this device; entries accepted by the server use the
/// server identifier and can be updated or deleted through the REST API.
class FeedbackService extends ChangeNotifier {
  FeedbackService([this._prefs, DateTime Function()? clock, this._api])
    : _clock = clock ?? DateTime.now {
    _load();
  }

  static const String storageKey = 'licensia.feedback';
  static const int maxMessageLength = 800;
  static const int maxEntries = 200;

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  final ApiClient? _api;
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

    final api = _api;
    if (api != null && api.hasSession) {
      try {
        final data = await api.post(
          '/feedback',
          body: {'category': category.name, 'message': clipped},
        );
        final entry = data is Map<String, dynamic>
            ? FeedbackEntry.fromJson(data)
            : null;
        if (entry != null) {
          _addEntry(entry);
          notifyListeners();
          await _save();
          return entry;
        }
        return null;
      } on ApiException catch (error) {
        if (!error.isNetwork) return null;
        // Offline: keep the feedback locally so it is not lost.
      }
    }

    final entry = FeedbackEntry(
      id: 'fb-${_clock().microsecondsSinceEpoch}',
      category: category,
      message: clipped,
      createdAt: _clock(),
      authorEmail: authorEmail?.trim().isEmpty ?? true
          ? null
          : authorEmail!.trim(),
    );
    _addEntry(entry);
    notifyListeners();
    await _save();
    return entry;
  }

  Future<bool> updateStatus(String id, FeedbackStatus status) async {
    final api = _api;
    if (api != null && api.hasSession && !_isLocalOnly(id)) {
      try {
        final data = await api.patch(
          '/feedback/$id',
          body: {'status': status.name},
        );
        final updated = data is Map<String, dynamic>
            ? FeedbackEntry.fromJson(data)
            : null;
        if (updated == null) return false;
        _replaceEntry(updated);
        notifyListeners();
        await _save();
        return true;
      } on ApiException {
        return false;
      }
    }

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
    final api = _api;
    if (api != null && api.hasSession && !_isLocalOnly(id)) {
      try {
        final data = await api.patch(
          '/feedback/$id',
          body: {'adminNote': note},
        );
        final updated = data is Map<String, dynamic>
            ? FeedbackEntry.fromJson(data)
            : null;
        if (updated == null) return false;
        _replaceEntry(updated);
        notifyListeners();
        await _save();
        return true;
      } on ApiException {
        return false;
      }
    }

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
    final api = _api;
    if (api != null && api.hasSession && !_isLocalOnly(id)) {
      try {
        await api.delete('/feedback/$id');
      } on ApiException {
        return false;
      }
    }

    final previousLength = _entries.length;
    _entries = _entries.where((entry) => entry.id != id).toList();
    if (_entries.length == previousLength) return false;
    notifyListeners();
    await _save();
    return true;
  }

  /// Pulls feedback visible to the signed-in account.
  ///
  /// Administrators receive every entry, learners only their own. Entries
  /// created while offline on this device are kept alongside server entries.
  /// Returns `true` when the pull succeeded.
  Future<bool> syncFromCloud() async {
    final api = _api;
    if (api == null || !api.hasSession) return false;

    // Upload feedback written while offline first, replacing each local entry
    // with the server copy so the pull below does not duplicate it.
    final localOnly = _entries
        .where((entry) => _isLocalOnly(entry.id))
        .toList(growable: false);
    for (final entry in localOnly) {
      try {
        final data = await api.post(
          '/feedback',
          body: {'category': entry.category.name, 'message': entry.message},
        );
        if (data is! Map<String, dynamic>) return false;
        final saved = FeedbackEntry.fromJson(data);
        if (saved == null) return false;
        _entries = _entries
            .map((item) => item.id == entry.id ? saved : item)
            .toList();
      } on ApiException {
        // Auth or network failures keep the remaining local copies for the
        // next sync instead of losing them.
        return false;
      }
    }
    if (localOnly.isNotEmpty) {
      notifyListeners();
      await _save();
    }

    final dynamic data;
    try {
      data = await api.get('/feedback');
    } on ApiException {
      return false;
    }
    // The session may have ended while the request was in flight.
    if (!api.hasSession) return false;
    final list = data is Map ? data['entries'] : null;
    if (list is! List) return false;

    final remote = <FeedbackEntry>[];
    for (final item in list) {
      if (item is Map<String, dynamic>) {
        final entry = FeedbackEntry.fromJson(item);
        if (entry != null) remote.add(entry);
      }
    }
    // Keep any local entry that failed to upload or was written during sync.
    final remainingLocal = _entries
        .where(
          (entry) =>
              _isLocalOnly(entry.id) &&
              !remote.any((remoteEntry) => remoteEntry.id == entry.id),
        )
        .toList();
    _entries = <FeedbackEntry>[...remainingLocal, ...remote];
    if (_entries.length > maxEntries) {
      _entries = _entries.sublist(_entries.length - maxEntries);
    }
    notifyListeners();
    await _save();
    return true;
  }

  /// Clears the local cache on this device without touching the server.
  Future<void> reset() async {
    _entries = <FeedbackEntry>[];
    notifyListeners();
    await _prefs?.remove(storageKey);
  }

  static bool _isLocalOnly(String id) => id.startsWith('fb-');

  void _addEntry(FeedbackEntry entry) {
    _entries = <FeedbackEntry>[..._entries, entry];
    if (_entries.length > maxEntries) {
      _entries = _entries.sublist(_entries.length - maxEntries);
    }
  }

  void _replaceEntry(FeedbackEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index < 0) {
      _entries = <FeedbackEntry>[..._entries, entry];
    } else {
      _entries = List<FeedbackEntry>.of(_entries)..[index] = entry;
    }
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

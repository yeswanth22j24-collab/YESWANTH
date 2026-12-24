import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/work_log_entry.dart';

/// Function 5 persistence layer using offline SharedPreferences storage.
class WorkLogStorageService {
  const WorkLogStorageService();

  static const String _storageKey = 'tractor_work_logs_v1';

  /// Loads saved work log entries ordered newest-first.
  Future<List<WorkLogEntry>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return [];
      final entries = decoded
          .whereType<Map<String, dynamic>>()
          .map(WorkLogEntry.fromJson)
          .toList();
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    } on FormatException {
      return [];
    }
  }

  /// Persists the provided [entries] list as JSON.
  Future<void> saveEntries(List<WorkLogEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  /// Prepends a new entry and saves the updated list.
  Future<List<WorkLogEntry>> addEntry(
    List<WorkLogEntry> current,
    WorkLogEntry entry,
  ) async {
    final updated = [entry, ...current];
    await saveEntries(updated);
    return updated;
  }

  /// Removes the entry with matching [id] and persists the result.
  Future<List<WorkLogEntry>> deleteEntry(
    List<WorkLogEntry> current,
    String id,
  ) async {
    final updated = current.where((e) => e.id != id).toList();
    await saveEntries(updated);
    return updated;
  }

  /// Clears all saved work log entries from local storage.
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}

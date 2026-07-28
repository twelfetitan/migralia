import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

import '../models/migraine_entry.dart';

/// Replaces DatabaseHelper by saving and processing migraine logs
/// locally via SharedPreferences. Supports full cross-platform compatibility (web, desktop, mobile)
/// without extra native driver configuration.
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static const String _storageKey = 'migralia_entries';

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  // ---------------------------------------------------------------------------
  // CRUD Operations using SharedPreferences
  // ---------------------------------------------------------------------------

  /// Load all entries from SharedPreferences.
  Future<List<MigraineEntry>> getAllEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonStr = prefs.getString(_storageKey);
      if (jsonStr == null || jsonStr.isEmpty) return [];

      final List<dynamic> jsonList = jsonDecode(jsonStr);
      final entries = jsonList.map((map) => MigraineEntry.fromMap(map)).toList();

      // Order by date descending (newest first)
      entries.sort((a, b) => b.date.compareTo(a.date));
      return entries;
    } catch (e) {
      debugPrint('Error reading SharedPreferences: $e');
      return [];
    }
  }

  /// Save all entries back to SharedPreferences.
  Future<void> _saveAllEntries(List<MigraineEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = entries.map((e) => e.toMap()).toList();
    await prefs.setString(_storageKey, jsonEncode(jsonList));
  }

  /// Insert a new migraine entry.
  Future<int> insertEntry(MigraineEntry entry) async {
    final entries = await getAllEntries();

    // Assign a unique ID
    final int newId = entries.isEmpty
        ? 1
        : (entries.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);

    final newEntry = entry.copyWith(id: newId);
    entries.add(newEntry);

    await _saveAllEntries(entries);
    return newId;
  }

  /// Update an existing entry.
  Future<int> updateEntry(MigraineEntry entry) async {
    if (entry.id == null) return 0;
    final entries = await getAllEntries();

    final index = entries.indexWhere((e) => e.id == entry.id);
    if (index == -1) return 0;

    entries[index] = entry;
    await _saveAllEntries(entries);
    return 1;
  }

  /// Delete an entry by its ID.
  Future<int> deleteEntry(int id) async {
    final entries = await getAllEntries();
    final lengthBefore = entries.length;

    entries.removeWhere((e) => e.id == id);
    if (entries.length == lengthBefore) return 0;

    await _saveAllEntries(entries);
    return 1;
  }

  /// Get a single entry by its ID.
  Future<MigraineEntry?> getEntry(int id) async {
    final entries = await getAllEntries();
    try {
      return entries.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get entries within a date range (inclusive).
  Future<List<MigraineEntry>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final entries = await getAllEntries();
    final startOfDay = DateTime(start.year, start.month, start.day);
    final endOfDay = DateTime(end.year, end.month, end.day, 23, 59, 59);

    return entries.where((e) {
      return e.date.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
          e.date.isBefore(endOfDay.add(const Duration(seconds: 1)));
    }).toList();
  }

  /// Get all entries for a specific day.
  Future<List<MigraineEntry>> getEntriesForDay(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59);
    return getEntriesByDateRange(start, end);
  }

  /// Get all entries for a given month.
  Future<List<MigraineEntry>> getEntriesForMonth(int year, int month) async {
    final entries = await getAllEntries();
    return entries.where((e) => e.date.year == year && e.date.month == month).toList();
  }

  // ---------------------------------------------------------------------------
  // Statistics Queries
  // ---------------------------------------------------------------------------

  /// Total number of entries ever recorded.
  Future<int> getTotalCount() async {
    final entries = await getAllEntries();
    return entries.length;
  }

  /// Number of entries for a given month.
  Future<int> getCountForMonth(int year, int month) async {
    final entries = await getEntriesForMonth(year, month);
    return entries.length;
  }

  /// Monthly counts for the last N months (for bar chart).
  Future<List<MapEntry<DateTime, int>>> getMonthlyCounts(int months) async {
    final now = DateTime.now();
    final results = <MapEntry<DateTime, int>>[];

    for (int i = months - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final count = await getCountForMonth(date.year, date.month);
      results.add(MapEntry(date, count));
    }

    return results;
  }

  /// Average intensity per month for the last N months (for line chart).
  Future<List<MapEntry<DateTime, double>>> getMonthlyAverageIntensity(
    int months,
  ) async {
    final now = DateTime.now();
    final results = <MapEntry<DateTime, double>>[];

    for (int i = months - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final entries = await getEntriesForMonth(date.year, date.month);
      if (entries.isEmpty) {
        results.add(MapEntry(date, 0));
      } else {
        final avg = entries
                .map((e) => e.intensity.numericValue)
                .reduce((a, b) => a + b) /
            entries.length;
        results.add(MapEntry(date, avg));
      }
    }

    return results;
  }

  /// Count of entries per intensity level (for pie chart).
  Future<Map<String, int>> getIntensityDistribution() async {
    final entries = await getAllEntries();
    final map = <String, int>{};
    for (final entry in entries) {
      final key = entry.intensity.name;
      map[key] = (map[key] ?? 0) + 1;
    }
    return map;
  }

  /// Top triggers ranked by frequency (for horizontal bar chart).
  Future<List<MapEntry<String, int>>> getTopTriggers({int limit = 8}) async {
    final entries = await getAllEntries();
    final triggerCounts = <String, int>{};

    for (final entry in entries) {
      for (final trigger in entry.triggers) {
        triggerCounts[trigger] = (triggerCounts[trigger] ?? 0) + 1;
      }
    }

    final sorted = triggerCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(limit).toList();
  }

  /// Days since last migraine.
  Future<int?> getDaysSinceLastMigraine() async {
    final entries = await getAllEntries();
    if (entries.isEmpty) return null;

    // Entries are already sorted newest first
    final lastDate = entries.first.date;
    final diff = DateTime.now().difference(lastDate).inDays;
    return diff < 0 ? 0 : diff;
  }

  // ---------------------------------------------------------------------------
  // User Profile
  // ---------------------------------------------------------------------------

  static const String _userNameKey = 'migralia_user_name';

  /// Get the stored user name, or null if not set yet.
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  /// Save the user name.
  Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }
}

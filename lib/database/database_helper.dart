import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/migraine_entry.dart';

/// Singleton helper for SQLite database operations.
///
/// Handles creation, migration, and all CRUD operations for migraine entries.
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  static const String _tableName = 'migraines';
  static const int _dbVersion = 1;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  /// Returns the database instance, creating it if necessary.
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'migralia.db');

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        intensity TEXT NOT NULL,
        duration_hours REAL,
        triggers TEXT DEFAULT '',
        notes TEXT DEFAULT ''
      )
    ''');

    // Index on date for faster calendar queries.
    await db.execute(
      'CREATE INDEX idx_migraines_date ON $_tableName (date)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Reserved for future schema migrations.
  }

  // ---------------------------------------------------------------------------
  // CRUD Operations
  // ---------------------------------------------------------------------------

  /// Insert a new migraine entry. Returns the inserted row id.
  Future<int> insertEntry(MigraineEntry entry) async {
    final db = await database;
    return await db.insert(_tableName, entry.toMap());
  }

  /// Update an existing entry. Returns the number of rows affected.
  Future<int> updateEntry(MigraineEntry entry) async {
    final db = await database;
    return await db.update(
      _tableName,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  /// Delete an entry by its id. Returns the number of rows deleted.
  Future<int> deleteEntry(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Get a single entry by its id.
  Future<MigraineEntry?> getEntry(int id) async {
    final db = await database;
    final results = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (results.isEmpty) return null;
    return MigraineEntry.fromMap(results.first);
  }

  /// Get all entries, ordered by date descending (newest first).
  Future<List<MigraineEntry>> getAllEntries() async {
    final db = await database;
    final results = await db.query(
      _tableName,
      orderBy: 'date DESC',
    );
    return results.map((map) => MigraineEntry.fromMap(map)).toList();
  }

  /// Get entries within a date range (inclusive).
  Future<List<MigraineEntry>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final results = await db.query(
      _tableName,
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        start.toIso8601String(),
        DateTime(end.year, end.month, end.day, 23, 59, 59).toIso8601String(),
      ],
      orderBy: 'date DESC',
    );
    return results.map((map) => MigraineEntry.fromMap(map)).toList();
  }

  /// Get all entries for a specific day.
  Future<List<MigraineEntry>> getEntriesForDay(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59);
    return getEntriesByDateRange(start, end);
  }

  /// Get all entries for a given month.
  Future<List<MigraineEntry>> getEntriesForMonth(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return getEntriesByDateRange(start, end);
  }

  // ---------------------------------------------------------------------------
  // Statistics Queries
  // ---------------------------------------------------------------------------

  /// Total number of entries ever recorded.
  Future<int> getTotalCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_tableName',
    );
    return result.first['count'] as int;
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
    final db = await database;
    final results = await db.rawQuery(
      'SELECT intensity, COUNT(*) as count FROM $_tableName GROUP BY intensity',
    );
    final map = <String, int>{};
    for (final row in results) {
      map[row['intensity'] as String] = row['count'] as int;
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
    final db = await database;
    final result = await db.query(
      _tableName,
      orderBy: 'date DESC',
      limit: 1,
    );
    if (result.isEmpty) return null;

    final lastDate = DateTime.parse(result.first['date'] as String);
    return DateTime.now().difference(lastDate).inDays;
  }

  /// Close the database connection.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}

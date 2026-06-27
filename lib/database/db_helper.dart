import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/fitness_log.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitness_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        value REAL NOT NULL,
        details TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');
  }

  // Insert a log into the database
  Future<FitnessLog> insertLog(FitnessLog log) async {
    final db = await instance.database;
    final id = await db.insert('logs', log.toMap());
    return log.copyWith(id: id);
  }

  // Get all logs for a specific calendar date (formatted as YYYY-MM-DD)
  Future<List<FitnessLog>> getLogsForDate(DateTime date) async {
    final db = await instance.database;
    final dateStr = _formatDate(date);
    
    final result = await db.query(
      'logs',
      where: 'date(timestamp) = date(?)',
      whereArgs: [dateStr],
      orderBy: 'timestamp DESC',
    );

    return result.map((json) => FitnessLog.fromMap(json)).toList();
  }

  // Aggregates totals by type for a specific date
  Future<Map<String, double>> getDailyAggregation(DateTime date) async {
    final db = await instance.database;
    final dateStr = _formatDate(date);

    final result = await db.rawQuery('''
      SELECT type, SUM(value) as total 
      FROM logs 
      WHERE date(timestamp) = date(?) 
      GROUP BY type
    ''', [dateStr]);

    final Map<String, double> aggregates = {
      FitnessLog.typeSteps: 0.0,
      FitnessLog.typeWorkout: 0.0,
      FitnessLog.typeCalories: 0.0,
    };

    for (var row in result) {
      final type = row['type'] as String;
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      if (aggregates.containsKey(type)) {
        aggregates[type] = total;
      }
    }

    return aggregates;
  }

  // Gets last 7 days of aggregates grouped by date and type for the progress charts
  Future<List<Map<String, dynamic>>> getWeeklyAggregation(DateTime date) async {
    final db = await instance.database;
    // Calculate 6 days ago (for a 7-day range ending today)
    final startDate = date.subtract(const Duration(days: 6));
    final startDateStr = _formatDate(startDate);

    final result = await db.rawQuery('''
      SELECT date(timestamp) as log_date, type, SUM(value) as total 
      FROM logs 
      WHERE date(timestamp) >= date(?) 
      GROUP BY log_date, type
      ORDER BY log_date ASC
    ''', [startDateStr]);

    return result;
  }

  // Delete a log
  Future<int> deleteLog(int id) async {
    final db = await instance.database;
    return await db.delete(
      'logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Clear all data (optional utility)
  Future<int> clearAllLogs() async {
    final db = await instance.database;
    return await db.delete('logs');
  }

  // Formats date to YYYY-MM-DD
  String _formatDate(DateTime date) {
    return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}

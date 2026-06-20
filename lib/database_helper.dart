import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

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
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE daily_summary (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT UNIQUE,
        steps INTEGER DEFAULT 0,
        calories_burned INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE workouts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        type TEXT,
        duration INTEGER,
        calories INTEGER
      )
    ''');
  }

  Future<void> logWorkout(String type, int duration, int calories, String date) async {
    final db = await instance.database;
    await db.insert('workouts', {'date': date, 'type': type, 'duration': duration, 'calories': calories});

    await db.rawInsert('''
      INSERT INTO daily_summary (date, calories_burned) VALUES (?, ?)
      ON CONFLICT(date) DO UPDATE SET calories_burned = calories_burned + ?
    ''', [date, calories, calories]);
  }

  Future<void> updateSteps(int steps, String date) async {
    final db = await instance.database;
    await db.rawInsert('''
      INSERT INTO daily_summary (date, steps) VALUES (?, ?)
      ON CONFLICT(date) DO UPDATE SET steps = steps + ?
    ''', [date, steps, steps]);
  }

  Future<Map<String, dynamic>> getDailyData(String date) async {
    final db = await instance.database;
    final maps = await db.query('daily_summary', where: 'date = ?', whereArgs: [date]);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return {'steps': 0, 'calories_burned': 0};
  }
}
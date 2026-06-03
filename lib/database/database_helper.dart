import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';
import '../models/workout_model.dart';
import '../models/goal_model.dart';
import '../models/stats_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fittrack.db');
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
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    // Users table
    await db.execute('''
      CREATE TABLE users (
        id $idType,
        name $textType,
        age $intType,
        gender $textType,
        height $realType,
        weight $realType
      )
    ''');

    // Daily stats table
    await db.execute('''
      CREATE TABLE daily_stats (
        id $idType,
        date TEXT NOT NULL UNIQUE,
        steps $intType,
        distance $realType,
        calories $realType,
        active_time $intType
      )
    ''');

    // Workouts table
    await db.execute('''
      CREATE TABLE workouts (
        id $idType,
        exercise_type $textType,
        duration $intType,
        calories $realType,
        notes TEXT,
        date $textType
      )
    ''');

    // Goals table
    await db.execute('''
      CREATE TABLE goals (
        id $idType,
        daily_steps $intType,
        weekly_exercise $intType,
        weight_goal $realType
      )
    ''');

  }

  // --- USER OPERATIONS ---
  Future<UserModel?> getUser() async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [1]);

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> saveUser(UserModel user) async {
    final db = await instance.database;
    return db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateUser(UserModel user) async {
    return saveUser(user);
  }

  // --- GOAL OPERATIONS ---
  Future<GoalModel?> getGoals() async {
    final db = await instance.database;
    final maps = await db.query('goals', where: 'id = ?', whereArgs: [1]);

    if (maps.isNotEmpty) {
      return GoalModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> saveGoals(GoalModel goals) async {
    final db = await instance.database;
    return db.insert(
      'goals',
      goals.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateGoals(GoalModel goals) async {
    return saveGoals(goals);
  }

  // --- DAILY STATS OPERATIONS ---
  Future<DailyStatsModel?> getStatsByDate(String date) async {
    final db = await instance.database;
    final maps = await db.query(
      'daily_stats',
      where: 'date = ?',
      whereArgs: [date],
    );

    if (maps.isNotEmpty) {
      return DailyStatsModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertOrUpdateStats(DailyStatsModel stats) async {
    final db = await instance.database;
    return await db.insert(
      'daily_stats',
      stats.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DailyStatsModel>> getStatsForDateRange(String startDate, String endDate) async {
    final db = await instance.database;
    final result = await db.query(
      'daily_stats',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC',
    );

    return result.map((json) => DailyStatsModel.fromMap(json)).toList();
  }

  Future<List<DailyStatsModel>> getAllStats() async {
    final db = await instance.database;
    final result = await db.query('daily_stats', orderBy: 'date DESC');
    return result.map((json) => DailyStatsModel.fromMap(json)).toList();
  }

  // --- WORKOUT OPERATIONS ---
  Future<int> insertWorkout(WorkoutModel workout) async {
    final db = await instance.database;
    return await db.insert('workouts', workout.toMap());
  }

  Future<int> updateWorkout(WorkoutModel workout) async {
    final db = await instance.database;
    return await db.update(
      'workouts',
      workout.toMap(),
      where: 'id = ?',
      whereArgs: [workout.id],
    );
  }

  Future<int> deleteWorkout(int id) async {
    final db = await instance.database;
    return await db.delete(
      'workouts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<WorkoutModel>> getWorkoutsForDate(String date) async {
    final db = await instance.database;
    // Format match for YYYY-MM-DD prefix in notes/datetime
    final result = await db.query(
      'workouts',
      where: 'date LIKE ?',
      whereArgs: ['$date%'],
      orderBy: 'date DESC',
    );

    return result.map((json) => WorkoutModel.fromMap(json)).toList();
  }

  Future<List<WorkoutModel>> getWorkoutsForDateRange(String startDate, String endDate) async {
    final db = await instance.database;
    // Filter workouts between dates (dates are YYYY-MM-DD prefix or text-comparable)
    final result = await db.query(
      'workouts',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, '$endDate 23:59:59'],
      orderBy: 'date DESC',
    );

    return result.map((json) => WorkoutModel.fromMap(json)).toList();
  }

  Future<List<WorkoutModel>> getAllWorkouts() async {
    final db = await instance.database;
    final result = await db.query('workouts', orderBy: 'date DESC');
    return result.map((json) => WorkoutModel.fromMap(json)).toList();
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}

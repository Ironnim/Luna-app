import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class LunaDatabase {
  static final LunaDatabase instance = LunaDatabase._();
  LunaDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'luna_offline.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            display_name TEXT NOT NULL DEFAULT '',
            mode TEXT NOT NULL DEFAULT 'trackCycle',
            theme_id TEXT NOT NULL DEFAULT 'pinkCoral',
            temp_unit TEXT NOT NULL DEFAULT 'celsius',
            default_cycle_length INTEGER NOT NULL DEFAULT 28,
            default_period_length INTEGER NOT NULL DEFAULT 5,
            default_luteal_length INTEGER NOT NULL DEFAULT 14,
            lmp_date TEXT,
            due_date TEXT,
            onboarding_done INTEGER NOT NULL DEFAULT 0,
            pin_hash TEXT,
            pin_salt TEXT,
            biometric_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_period_enabled INTEGER NOT NULL DEFAULT 1,
            reminder_period_days_before INTEGER NOT NULL DEFAULT 2,
            reminder_fertile_enabled INTEGER NOT NULL DEFAULT 1,
            reminder_bbt_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_bbt_hour INTEGER NOT NULL DEFAULT 7,
            reminder_bbt_minute INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE period_days (
            date TEXT PRIMARY KEY,
            flow TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE daily_logs (
            date TEXT PRIMARY KEY,
            flow TEXT,
            cervical_mucus TEXT,
            symptoms_json TEXT NOT NULL DEFAULT '[]',
            moods_json TEXT NOT NULL DEFAULT '[]',
            intimacy TEXT,
            bbt_celsius REAL,
            notes TEXT NOT NULL DEFAULT '',
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE lh_tests (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            recorded_at TEXT NOT NULL,
            image_path TEXT,
            tc_ratio REAL NOT NULL,
            auto_ratio REAL NOT NULL,
            control_intensity REAL NOT NULL,
            test_intensity REAL NOT NULL,
            c_position REAL NOT NULL DEFAULT 0.32,
            t_position REAL NOT NULL DEFAULT 0.68,
            tag TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.insert('user_profile', const UserProfile().toMap());
      },
    );
    return _db!;
  }

  Future<UserProfile> loadProfile() async {
    final db = await database;
    final rows = await db.query('user_profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return const UserProfile();
    return UserProfile.fromMap(rows.first);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final db = await database;
    await db.insert(
      'user_profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PeriodDay>> loadPeriodDays() async {
    final db = await database;
    final rows = await db.query('period_days', orderBy: 'date ASC');
    return rows.map(PeriodDay.fromMap).toList();
  }

  Future<void> upsertPeriodDay(PeriodDay day) async {
    final db = await database;
    await db.insert(
      'period_days',
      day.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deletePeriodDay(DateTime date) async {
    final db = await database;
    await db.delete('period_days', where: 'date = ?', whereArgs: [toIsoDate(date)]);
  }

  Future<List<DailyLog>> loadDailyLogs() async {
    final db = await database;
    final rows = await db.query('daily_logs', orderBy: 'date ASC');
    return rows.map(DailyLog.fromMap).toList();
  }

  Future<void> upsertDailyLog(DailyLog log) async {
    final db = await database;
    if (!log.hasAnyData) {
      await db.delete('daily_logs', where: 'date = ?', whereArgs: [toIsoDate(log.date)]);
    } else {
      await db.insert(
        'daily_logs',
        log.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<LhTest>> loadLhTests() async {
    final db = await database;
    final rows = await db.query('lh_tests', orderBy: 'date DESC, recorded_at DESC');
    return rows.map(LhTest.fromMap).toList();
  }

  Future<int> insertLhTest(LhTest test) async {
    final db = await database;
    return db.insert('lh_tests', test.toMap());
  }

  Future<void> updateLhTest(LhTest test) async {
    final db = await database;
    await db.update(
      'lh_tests',
      test.toMap(),
      where: 'id = ?',
      whereArgs: [test.id],
    );
  }

  Future<void> deleteLhTest(int id) async {
    final db = await database;
    await db.delete('lh_tests', where: 'id = ?', whereArgs: [id]);
  }
}

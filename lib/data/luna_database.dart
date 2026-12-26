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
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            display_name TEXT NOT NULL DEFAULT '',
            mode TEXT NOT NULL DEFAULT 'trackCycle',
            theme_id TEXT NOT NULL DEFAULT 'pinkCoral',
            previous_light_theme_id TEXT NOT NULL DEFAULT 'pinkCoral',
            language_code TEXT NOT NULL DEFAULT 'en',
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
            reminder_restock_enabled INTEGER NOT NULL DEFAULT 1,
            reminder_fertile_enabled INTEGER NOT NULL DEFAULT 1,
            reminder_bbt_enabled INTEGER NOT NULL DEFAULT 0,
            reminder_bbt_hour INTEGER NOT NULL DEFAULT 7,
            reminder_bbt_minute INTEGER NOT NULL DEFAULT 0,
            product_timer_end_iso TEXT,
            product_timer_hours INTEGER,
            last_backup_at_iso TEXT,
            backup_reminder_dismissed_at_iso TEXT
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

        await db.execute('''
          CREATE TABLE cycle_reflections (
            cycle_start TEXT PRIMARY KEY,
            tags_json TEXT NOT NULL DEFAULT '[]',
            note TEXT NOT NULL DEFAULT '',
            updated_at TEXT NOT NULL
          )
        ''');

        await db.insert('user_profile', const UserProfile().toMap());
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        final info = await db.rawQuery('PRAGMA table_info(user_profile)');
        final existingCols = info.map((r) => r['name'] as String).toSet();
        Future<void> addCol(String name, String ddl) async {
          if (!existingCols.contains(name)) {
            await db.execute('ALTER TABLE user_profile ADD COLUMN $ddl');
            existingCols.add(name);
          }
        }

        if (oldVersion < 2) {
          await addCol(
            'previous_light_theme_id',
            "previous_light_theme_id TEXT NOT NULL DEFAULT 'pinkCoral'",
          );
          await addCol(
            'language_code',
            "language_code TEXT NOT NULL DEFAULT 'en'",
          );
          await addCol(
            'reminder_restock_enabled',
            'reminder_restock_enabled INTEGER NOT NULL DEFAULT 1',
          );
          await addCol(
            'product_timer_end_iso',
            'product_timer_end_iso TEXT',
          );
          await addCol(
            'product_timer_hours',
            'product_timer_hours INTEGER',
          );

          await db.execute('''
            CREATE TABLE IF NOT EXISTS cycle_reflections (
              cycle_start TEXT PRIMARY KEY,
              tags_json TEXT NOT NULL DEFAULT '[]',
              note TEXT NOT NULL DEFAULT '',
              updated_at TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 3) {
          await addCol(
            'last_backup_at_iso',
            'last_backup_at_iso TEXT',
          );
          await addCol(
            'backup_reminder_dismissed_at_iso',
            'backup_reminder_dismissed_at_iso TEXT',
          );
        }
      },
    );
    return _db!;
  }

  Future<UserProfile> loadProfile() async {
    final db = await database;
    final rows = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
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

  Future<void> upsertPeriodDays(List<PeriodDay> days) async {
    if (days.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final day in days) {
      batch.insert(
        'period_days',
        day.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> deletePeriodDay(DateTime date) async {
    final db = await database;
    await db.delete('period_days', where: 'date = ?', whereArgs: [toIsoDate(date)]);
  }

  Future<void> deletePeriodDays(List<DateTime> dates) async {
    if (dates.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final date in dates) {
      batch.delete('period_days', where: 'date = ?', whereArgs: [toIsoDate(date)]);
    }
    await batch.commit(noResult: true);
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

  Future<void> upsertDailyLogs(List<DailyLog> logs) async {
    if (logs.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final log in logs) {
      if (!log.hasAnyData) {
        batch.delete('daily_logs', where: 'date = ?', whereArgs: [toIsoDate(log.date)]);
      } else {
        batch.insert(
          'daily_logs',
          log.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
    await batch.commit(noResult: true);
  }

  /// Atomically replaces all user records inside a single SQLite transaction.
  /// If any write fails, SQLite rolls back completely so existing data stays intact.
  Future<void> replaceAllData({
    required UserProfile profile,
    required List<PeriodDay> periodDays,
    required List<DailyLog> dailyLogs,
    required List<LhTest> lhTests,
    required List<CycleReflection> reflections,
  }) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('period_days');
      await txn.delete('daily_logs');
      await txn.delete('lh_tests');
      await txn.delete('cycle_reflections');

      await txn.insert(
        'user_profile',
        profile.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final batch = txn.batch();
      for (final day in periodDays) {
        batch.insert(
          'period_days',
          day.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final log in dailyLogs) {
        if (log.hasAnyData) {
          batch.insert(
            'daily_logs',
            log.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
      for (final test in lhTests) {
        batch.insert('lh_tests', test.toMap()..remove('id'));
      }
      for (final reflection in reflections) {
        if (reflection.tags.isNotEmpty || reflection.note.trim().isNotEmpty) {
          batch.insert(
            'cycle_reflections',
            reflection.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
      await batch.commit(noResult: true);
    });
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

  Future<List<CycleReflection>> loadCycleReflections() async {
    final db = await database;
    final rows = await db.query('cycle_reflections', orderBy: 'cycle_start DESC');
    return rows.map(CycleReflection.fromMap).toList();
  }

  Future<void> upsertCycleReflection(CycleReflection reflection) async {
    final db = await database;
    if (reflection.tags.isEmpty && reflection.note.trim().isEmpty) {
      await db.delete(
        'cycle_reflections',
        where: 'cycle_start = ?',
        whereArgs: [toIsoDate(reflection.cycleStart)],
      );
    } else {
      await db.insert(
        'cycle_reflections',
        reflection.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}

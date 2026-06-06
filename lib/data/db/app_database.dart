import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class AppDatabase {
  AppDatabase({
    DatabaseFactory? databaseFactoryOverride,
    String? databaseNameOverride,
  }) : _databaseFactoryOverride = databaseFactoryOverride,
       _databaseNameOverride = databaseNameOverride;

  static final AppDatabase instance = AppDatabase();

  static const String databaseName = 'hostel_attendance.db';
  static const int databaseVersion = 3;

  final DatabaseFactory? _databaseFactoryOverride;
  final String? _databaseNameOverride;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _openDatabase();
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<String> getDatabasePath() async {
    return _databasePath();
  }

  Future<Database> _openDatabase() async {
    final factory = await _databaseFactory();
    final path = await _databasePath();

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await _migrateToVersion2(db);
          }
          if (oldVersion < 3) {
            await _migrateToVersion3(db);
          }
        },
      ),
    );
  }

  Future<DatabaseFactory> _databaseFactory() async {
    if (_databaseFactoryOverride != null) {
      return _databaseFactoryOverride;
    }

    if (kIsWeb) {
      return databaseFactoryFfiWebNoWebWorker;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return databaseFactory;
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        sqfliteFfiInit();
        return databaseFactoryFfi;
      case TargetPlatform.fuchsia:
        return databaseFactory;
    }
  }

  Future<String> _databasePath() async {
    if (_databaseNameOverride != null) {
      return _databaseNameOverride;
    }

    if (kIsWeb) {
      return databaseName;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        final basePath = await getDatabasesPath();
        return p.join(basePath, databaseName);
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        return p.join(await getDatabasesPath(), databaseName);
      case TargetPlatform.fuchsia:
        return databaseName;
    }
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE rooms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        floor INTEGER,
        capacity INTEGER NOT NULL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        registration_no TEXT NOT NULL UNIQUE,
        phone TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      CREATE TABLE room_assignments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        room_id INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
        FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        room_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        status TEXT NOT NULL,
        marked_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        note TEXT,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
        FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
        UNIQUE(student_id, date)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_room_assignments_room_date ON room_assignments(room_id, start_date, end_date)',
    );
    await db.execute(
      'CREATE UNIQUE INDEX idx_room_assignments_active_student ON room_assignments(student_id) WHERE end_date IS NULL',
    );
    await db.execute('''
      CREATE TABLE out_passes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        reason TEXT NOT NULL,
        out_time TEXT NOT NULL,
        expected_return_time TEXT,
        returned_time TEXT,
        note TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE UNIQUE INDEX idx_out_passes_active_student ON out_passes(student_id) WHERE returned_time IS NULL',
    );
    await db.execute(
      'CREATE INDEX idx_attendance_records_date_room ON attendance_records(date, room_id)',
    );
  }

  Future<void> _migrateToVersion2(Database db) async {
    await db.execute('ALTER TABLE rooms RENAME TO rooms_old');

    await db.execute('''
      CREATE TABLE rooms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        floor INTEGER,
        capacity INTEGER NOT NULL,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await db.execute('''
      INSERT INTO rooms (id, name, floor, capacity, created_at)
      SELECT
        rooms_old.id,
        rooms_old.name,
        rooms_old.floor,
        COALESCE(
          CASE WHEN rooms_old.capacity > 0 THEN rooms_old.capacity END,
          (
            SELECT CASE
              WHEN COUNT(*) > 0 THEN COUNT(*)
              ELSE 1
            END
            FROM room_assignments
            WHERE room_assignments.room_id = rooms_old.id
              AND room_assignments.end_date IS NULL
          ),
          1
        ),
        rooms_old.created_at
      FROM rooms_old
    ''');

    await db.execute('DROP TABLE rooms_old');

    await _normalizeAssignmentRanges(db);

    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_room_assignments_active_student ON room_assignments(student_id) WHERE end_date IS NULL',
    );
  }

  Future<void> _migrateToVersion3(Database db) async {
    await db.execute('''
      CREATE TABLE out_passes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        reason TEXT NOT NULL,
        out_time TEXT NOT NULL,
        expected_return_time TEXT,
        returned_time TEXT,
        note TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE UNIQUE INDEX idx_out_passes_active_student ON out_passes(student_id) WHERE returned_time IS NULL',
    );
  }

  Future<void> _normalizeAssignmentRanges(Database db) async {
    final rows = await db.query(
      'room_assignments',
      orderBy: 'student_id ASC, start_date ASC, id ASC',
    );

    final assignments = rows.map((row) {
      return (
        id: row['id'] as int,
        studentId: row['student_id'] as int,
        startDate: DateTime.parse(row['start_date'] as String),
      );
    }).toList();

    for (var index = 0; index < assignments.length - 1; index++) {
      final current = assignments[index];
      final next = assignments[index + 1];

      if (current.studentId != next.studentId) {
        continue;
      }

      final normalizedEndDate = DateTime(
        next.startDate.year,
        next.startDate.month,
        next.startDate.day - 1,
      );

      await db.update(
        'room_assignments',
        {'end_date': normalizedEndDate.toIso8601String()},
        where: 'id = ?',
        whereArgs: [current.id],
      );
    }
  }
}

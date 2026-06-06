import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/attendance_record_model.dart';
import '../models/attendance_entry_input.dart';
import '../models/attendance_filters.dart';
import '../models/attendance_history_entry.dart';
import '../models/attendance_status.dart';
import '../models/daily_room_report.dart';
import '../models/dashboard_summary.dart';
import '../models/room_attendance_student.dart';
import '../models/student_period_report.dart';

class AttendanceRepository {
  AttendanceRepository(this._database);

  final AppDatabase _database;

  Future<List<RoomAttendanceStudent>> getStudentsForRoomOnDate({
    required int roomId,
    required DateTime date,
  }) async {
    final normalizedDate = _normalizeDate(date);
    final database = await _database.database;
    final rows = await database.rawQuery(
      '''
      SELECT
        students.id AS student_id,
        students.name AS student_name,
        students.registration_no AS registration_no,
        rooms.id AS room_id,
        rooms.name AS room_name,
        out_passes.id AS active_out_pass_id,
        out_passes.reason AS active_out_pass_reason,
        out_passes.out_time AS active_out_pass_out_time
      FROM room_assignments
      INNER JOIN students ON students.id = room_assignments.student_id
      INNER JOIN rooms ON rooms.id = room_assignments.room_id
      LEFT JOIN out_passes
        ON out_passes.student_id = students.id
       AND out_passes.returned_time IS NULL
      WHERE room_assignments.room_id = ?
        AND room_assignments.start_date <= ?
        AND (
          room_assignments.end_date IS NULL
          OR room_assignments.end_date >= ?
        )
        AND students.is_active = 1
      ORDER BY students.name ASC
      ''',
      [
        roomId,
        normalizedDate.toIso8601String(),
        normalizedDate.toIso8601String(),
      ],
    );

    return rows.map((row) {
      return RoomAttendanceStudent(
        studentId: row['student_id'] as int,
        studentName: row['student_name'] as String,
        registrationNo: row['registration_no'] as String,
        roomId: row['room_id'] as int,
        roomName: row['room_name'] as String,
        activeOutPassId: row['active_out_pass_id'] as int?,
        activeOutPassReason: row['active_out_pass_reason'] as String?,
        activeOutPassOutTime: row['active_out_pass_out_time'] == null
            ? null
            : DateTime.parse(row['active_out_pass_out_time'] as String),
      );
    }).toList();
  }

  Future<void> saveDailyAttendance({
    required int roomId,
    required DateTime date,
    required List<AttendanceEntryInput> records,
  }) async {
    final normalizedDate = _normalizeDate(date);
    final database = await _database.database;

    await database.transaction((transaction) async {
      for (final record in records) {
        await transaction.insert(
          'attendance_records',
          {
            'student_id': record.studentId,
            'room_id': roomId,
            'date': normalizedDate.toIso8601String(),
            'status': record.status.name,
            'marked_at': DateTime.now().toIso8601String(),
            'note': record.note?.trim(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<AttendanceRecordModel>> getAttendanceByDate(DateTime date) async {
    final normalizedDate = _normalizeDate(date);
    final database = await _database.database;
    final rows = await database.query(
      'attendance_records',
      where: 'date = ?',
      whereArgs: [normalizedDate.toIso8601String()],
      orderBy: 'room_id ASC, student_id ASC',
    );
    return rows.map(AttendanceRecordModel.fromMap).toList();
  }

  Future<List<AttendanceHistoryEntry>> getAttendanceHistory(
    AttendanceFilters filters,
  ) async {
    final database = await _database.database;
    final conditions = <String>[];
    final arguments = <Object?>[];

    if (filters.dateFrom != null) {
      conditions.add('attendance_records.date >= ?');
      arguments.add(_normalizeDate(filters.dateFrom!).toIso8601String());
    }

    if (filters.dateTo != null) {
      conditions.add('attendance_records.date <= ?');
      arguments.add(_normalizeDate(filters.dateTo!).toIso8601String());
    }

    if (filters.roomId != null) {
      conditions.add('attendance_records.room_id = ?');
      arguments.add(filters.roomId);
    }

    if (filters.studentId != null) {
      conditions.add('attendance_records.student_id = ?');
      arguments.add(filters.studentId);
    }

    if (filters.status != null) {
      conditions.add('attendance_records.status = ?');
      arguments.add(filters.status!.name);
    }

    final whereClause = conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}';
    final rows = await database.rawQuery(
      '''
      SELECT
        attendance_records.id,
        attendance_records.student_id,
        attendance_records.room_id,
        attendance_records.date,
        attendance_records.status,
        attendance_records.marked_at,
        attendance_records.note,
        students.name AS student_name,
        students.registration_no,
        rooms.name AS room_name
      FROM attendance_records
      INNER JOIN students ON students.id = attendance_records.student_id
      INNER JOIN rooms ON rooms.id = attendance_records.room_id
      $whereClause
      ORDER BY attendance_records.date DESC, rooms.name ASC, students.name ASC
      ''',
      arguments,
    );

    return rows.map((row) {
      return AttendanceHistoryEntry(
        recordId: row['id'] as int,
        studentId: row['student_id'] as int,
        studentName: row['student_name'] as String,
        registrationNo: row['registration_no'] as String,
        roomId: row['room_id'] as int,
        roomName: row['room_name'] as String,
        date: DateTime.parse(row['date'] as String),
        status: AttendanceStatus.values.byName(row['status'] as String),
        markedAt: DateTime.parse(row['marked_at'] as String),
        note: row['note'] as String?,
      );
    }).toList();
  }

  Future<bool> hasPendingAttendanceForDate(DateTime date) async {
    final normalizedDate = _normalizeDate(date);
    final database = await _database.database;
    final rows = await database.rawQuery(
      '''
      SELECT room_assignments.room_id
      FROM room_assignments
      INNER JOIN students ON students.id = room_assignments.student_id
      LEFT JOIN attendance_records
        ON attendance_records.student_id = room_assignments.student_id
       AND attendance_records.room_id = room_assignments.room_id
       AND attendance_records.date = ?
      WHERE room_assignments.start_date <= ?
        AND (
          room_assignments.end_date IS NULL
          OR room_assignments.end_date >= ?
        )
        AND students.is_active = 1
      GROUP BY room_assignments.room_id
      HAVING COUNT(DISTINCT room_assignments.student_id)
          > COUNT(DISTINCT attendance_records.student_id)
      LIMIT 1
      ''',
      [
        normalizedDate.toIso8601String(),
        normalizedDate.toIso8601String(),
        normalizedDate.toIso8601String(),
      ],
    );

    return rows.isNotEmpty;
  }

  Future<DashboardSummary> getDashboardSummary(DateTime date) async {
    final normalizedDate = _normalizeDate(date);
    final database = await _database.database;

    final totalRoomsRow =
        (await database.rawQuery('SELECT COUNT(*) AS count FROM rooms')).first;
    final totalStudentsRow =
        (await database.rawQuery('SELECT COUNT(*) AS count FROM students')).first;
    final assignedStudentRows = (await database.rawQuery(
      '''
      SELECT COUNT(DISTINCT student_id) AS count
      FROM room_assignments
      WHERE start_date <= ?
        AND (end_date IS NULL OR end_date >= ?)
      ''',
      [
        normalizedDate.toIso8601String(),
        normalizedDate.toIso8601String(),
      ],
    ))
        .first;
    final activeOutPassRows = (await database.rawQuery(
      '''
      SELECT COUNT(*) AS count
      FROM out_passes
      WHERE out_time <= ?
        AND (returned_time IS NULL OR returned_time > ?)
      ''',
      [
        normalizedDate
            .add(const Duration(days: 1))
            .subtract(const Duration(microseconds: 1))
            .toIso8601String(),
        normalizedDate.toIso8601String(),
      ],
    ))
        .first;
    final attendanceRows = await database.query(
      'attendance_records',
      where: 'date = ?',
      whereArgs: [normalizedDate.toIso8601String()],
    );

    final presentCount = attendanceRows.where((row) => row['status'] == 'present').length;
    final absentCount = attendanceRows.where((row) => row['status'] == 'absent').length;
    final leaveCount = attendanceRows.where((row) => row['status'] == 'leave').length;

    return DashboardSummary(
      totalRooms: (totalRoomsRow['count'] as int?) ?? 0,
      totalStudents: (totalStudentsRow['count'] as int?) ?? 0,
      assignedStudents: (assignedStudentRows['count'] as int?) ?? 0,
      outPassCount: (activeOutPassRows['count'] as int?) ?? 0,
      presentCount: presentCount,
      absentCount: absentCount,
      leaveCount: leaveCount,
    );
  }

  Future<List<DailyRoomReportSection>> getDailyRoomReport(DateTime date) async {
    final normalizedDate = _normalizeDate(date);
    final database = await _database.database;
    final roomRows = await database.rawQuery(
      '''
      SELECT
        rooms.id AS room_id,
        rooms.name AS room_name,
        students.id AS student_id,
        students.name AS student_name,
        students.registration_no AS registration_no,
        attendance_records.status AS attendance_status
      FROM room_assignments
      INNER JOIN rooms ON rooms.id = room_assignments.room_id
      INNER JOIN students ON students.id = room_assignments.student_id
      LEFT JOIN attendance_records
        ON attendance_records.student_id = students.id
       AND attendance_records.room_id = rooms.id
       AND attendance_records.date = ?
      WHERE room_assignments.start_date <= ?
        AND (room_assignments.end_date IS NULL OR room_assignments.end_date >= ?)
        AND students.is_active = 1
      ORDER BY rooms.name ASC, students.name ASC
      ''',
      [
        normalizedDate.toIso8601String(),
        normalizedDate.toIso8601String(),
        normalizedDate.toIso8601String(),
      ],
    );

    final sections = <int, List<DailyRoomReportStudent>>{};
    final roomNames = <int, String>{};

    for (final row in roomRows) {
      final roomId = row['room_id'] as int;
      roomNames[roomId] = row['room_name'] as String;
      sections.putIfAbsent(roomId, () => []);
      sections[roomId]!.add(
        DailyRoomReportStudent(
          studentId: row['student_id'] as int,
          studentName: row['student_name'] as String,
          registrationNo: row['registration_no'] as String,
          status: row['attendance_status'] == null
              ? AttendanceStatus.present
              : AttendanceStatus.values.byName(row['attendance_status'] as String),
        ),
      );
    }

    return sections.entries
        .map(
          (entry) => DailyRoomReportSection(
            roomId: entry.key,
            roomName: roomNames[entry.key] ?? 'Room ${entry.key}',
            students: entry.value,
          ),
        )
        .toList();
  }

  Future<StudentPeriodReport?> getStudentPeriodReport({
    required int studentId,
    required String studentName,
    required String registrationNo,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    final database = await _database.database;
    final from = _normalizeDate(dateFrom);
    final to = _normalizeDate(dateTo);

    final rows = await database.rawQuery(
      '''
      SELECT
        attendance_records.date AS attendance_date,
        attendance_records.status AS attendance_status,
        rooms.name AS room_name
      FROM attendance_records
      INNER JOIN rooms ON rooms.id = attendance_records.room_id
      WHERE attendance_records.student_id = ?
        AND attendance_records.date >= ?
        AND attendance_records.date <= ?
      ORDER BY attendance_records.date ASC, rooms.name ASC
      ''',
      [
        studentId,
        from.toIso8601String(),
        to.toIso8601String(),
      ],
    );

    return StudentPeriodReport(
      studentId: studentId,
      studentName: studentName,
      registrationNo: registrationNo,
      dateFrom: from,
      dateTo: to,
      entries: rows
          .map(
            (row) => StudentPeriodReportEntry(
              date: DateTime.parse(row['attendance_date'] as String),
              roomName: row['room_name'] as String,
              status: AttendanceStatus.values.byName(
                row['attendance_status'] as String,
              ),
            ),
          )
          .toList(),
    );
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

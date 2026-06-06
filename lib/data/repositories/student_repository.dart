import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/room_assignment_record.dart';
import '../models/student_list_item.dart';
import '../models/student_record.dart';
import 'repository_exception.dart';

class StudentRepository {
  StudentRepository(this._database);

  final AppDatabase _database;

  Future<List<StudentRecord>> getStudents() async {
    final database = await _database.database;
    final rows = await database.query('students', orderBy: 'name ASC');
    return rows.map(StudentRecord.fromMap).toList();
  }

  Future<StudentRecord?> getStudentById(int studentId) async {
    final database = await _database.database;
    final rows = await database.query(
      'students',
      where: 'id = ?',
      whereArgs: [studentId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return StudentRecord.fromMap(rows.first);
  }

  Future<List<StudentListItem>> getStudentsWithActiveRooms() async {
    final database = await _database.database;
    final rows = await database.rawQuery(
      '''
      SELECT
        students.id,
        students.name,
        students.registration_no,
        students.phone,
        students.is_active,
        rooms.id AS active_room_id,
        rooms.name AS active_room_name,
        room_assignments.start_date AS assignment_start_date
      FROM students
      LEFT JOIN room_assignments
        ON room_assignments.student_id = students.id
       AND room_assignments.end_date IS NULL
      LEFT JOIN rooms
        ON rooms.id = room_assignments.room_id
      ORDER BY students.name ASC
      ''',
    );

    return rows.map((row) {
      return StudentListItem(
        id: row['id'] as int,
        name: row['name'] as String,
        registrationNo: row['registration_no'] as String,
        phone: row['phone'] as String?,
        isActive: (row['is_active'] as int? ?? 1) == 1,
        activeRoomId: row['active_room_id'] as int?,
        activeRoomName: row['active_room_name'] as String?,
        assignmentStartDate: row['assignment_start_date'] == null
            ? null
            : DateTime.parse(row['assignment_start_date'] as String),
      );
    }).toList();
  }

  Future<int> createStudent({
    required String name,
    required String registrationNo,
    String? phone,
    bool isActive = true,
  }) async {
    final database = await _database.database;

    return database.insert('students', {
      'name': name.trim(),
      'registration_no': registrationNo.trim(),
      'phone': phone?.trim(),
      'is_active': isActive ? 1 : 0,
    });
  }

  Future<int> updateStudent(StudentRecord student) async {
    final database = await _database.database;

    return database.update(
      'students',
      student.toMap()..remove('created_at'),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int studentId) async {
    final database = await _database.database;
    return database.delete('students', where: 'id = ?', whereArgs: [studentId]);
  }

  Future<int> assignStudentToRoom({
    required int studentId,
    required int roomId,
    required DateTime startDate,
  }) async {
    final database = await _database.database;
    final normalizedStartDate = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    return database.transaction((transaction) async {
      final roomRows = await transaction.query(
        'rooms',
        columns: ['capacity'],
        where: 'id = ?',
        whereArgs: [roomId],
        limit: 1,
      );
      final roomRow = roomRows.isEmpty ? null : roomRows.first;

      if (roomRow == null) {
        throw const RepositoryException('Room not found.');
      }

      final activeAssignmentRows = await transaction.query(
        'room_assignments',
        where: 'student_id = ? AND end_date IS NULL',
        whereArgs: [studentId],
        limit: 1,
      );
      final activeAssignment =
          activeAssignmentRows.isEmpty ? null : activeAssignmentRows.first;

      final occupiedCount = Sqflite.firstIntValue(
        await transaction.rawQuery(
          '''
          SELECT COUNT(*) AS count
          FROM room_assignments
          WHERE room_id = ?
            AND start_date <= ?
            AND (end_date IS NULL OR end_date >= ?)
            AND student_id != ?
          ''',
          [
            roomId,
            normalizedStartDate.toIso8601String(),
            normalizedStartDate.toIso8601String(),
            studentId,
          ],
        ),
      ) ?? 0;

      final capacity = roomRow['capacity'] as int? ?? 0;
      if (occupiedCount >= capacity) {
        throw const RepositoryException('Room is full.');
      }

      if (activeAssignment != null) {
        final activeAssignmentId = activeAssignment['id'] as int;
        final activeRoomId = activeAssignment['room_id'] as int;
        final activeStartDate = DateTime.parse(
          activeAssignment['start_date'] as String,
        );

        if (activeRoomId == roomId && activeStartDate == normalizedStartDate) {
          return activeAssignmentId;
        }

        if (!normalizedStartDate.isAfter(activeStartDate)) {
          await transaction.update(
            'room_assignments',
            {
              'room_id': roomId,
              'start_date': normalizedStartDate.toIso8601String(),
            },
            where: 'id = ?',
            whereArgs: [activeAssignmentId],
          );
          return activeAssignmentId;
        }

        final previousEndDate = normalizedStartDate.subtract(
          const Duration(days: 1),
        );
        await transaction.update(
          'room_assignments',
          {'end_date': previousEndDate.toIso8601String()},
          where: 'id = ?',
          whereArgs: [activeAssignmentId],
        );
      }

      return transaction.insert(
        'room_assignments',
        RoomAssignmentRecord(
          studentId: studentId,
          roomId: roomId,
          startDate: normalizedStartDate,
        ).toMap()
          ..remove('id')
          ..remove('created_at'),
      );
    });
  }

  Future<int> endAssignment({
    required int assignmentId,
    required DateTime endDate,
  }) async {
    final database = await _database.database;
    final normalizedEndDate = DateTime(endDate.year, endDate.month, endDate.day);

    return database.update(
      'room_assignments',
      {
        'end_date': normalizedEndDate.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [assignmentId],
    );
  }
}

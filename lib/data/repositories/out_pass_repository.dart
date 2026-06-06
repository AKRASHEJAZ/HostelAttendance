import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/out_pass_list_item.dart';
import '../models/out_pass_record.dart';
import 'repository_exception.dart';

class OutPassRepository {
  OutPassRepository(this._database);

  final AppDatabase _database;

  Future<List<OutPassListItem>> getOutPasses({
    bool activeOnly = false,
  }) async {
    final database = await _database.database;
    final whereClause = activeOnly ? 'WHERE out_passes.returned_time IS NULL' : '';
    final rows = await database.rawQuery(
      '''
      SELECT
        out_passes.id,
        out_passes.student_id,
        out_passes.reason,
        out_passes.out_time,
        out_passes.expected_return_time,
        out_passes.returned_time,
        out_passes.note,
        students.name AS student_name,
        students.registration_no,
        rooms.name AS room_name
      FROM out_passes
      INNER JOIN students ON students.id = out_passes.student_id
      LEFT JOIN room_assignments
        ON room_assignments.student_id = students.id
       AND room_assignments.end_date IS NULL
      LEFT JOIN rooms ON rooms.id = room_assignments.room_id
      $whereClause
      ORDER BY
        CASE WHEN out_passes.returned_time IS NULL THEN 0 ELSE 1 END,
        out_passes.out_time DESC
      ''',
    );

    return rows.map((row) {
      return OutPassListItem(
        id: row['id'] as int,
        studentId: row['student_id'] as int,
        studentName: row['student_name'] as String,
        registrationNo: row['registration_no'] as String,
        roomName: row['room_name'] as String?,
        reason: row['reason'] as String,
        outTime: DateTime.parse(row['out_time'] as String),
        expectedReturnTime: row['expected_return_time'] == null
            ? null
            : DateTime.parse(row['expected_return_time'] as String),
        returnedTime: row['returned_time'] == null
            ? null
            : DateTime.parse(row['returned_time'] as String),
        note: row['note'] as String?,
      );
    }).toList();
  }

  Future<int> createOutPass({
    required int studentId,
    required String reason,
    required DateTime outTime,
    DateTime? expectedReturnTime,
    String? note,
  }) async {
    final normalizedOutTime = outTime;
    final normalizedExpectedReturn = expectedReturnTime;
    final database = await _database.database;

    return database.transaction((transaction) async {
      final studentRows = await transaction.query(
        'students',
        columns: ['is_active'],
        where: 'id = ?',
        whereArgs: [studentId],
        limit: 1,
      );

      if (studentRows.isEmpty) {
        throw const RepositoryException('Student not found.');
      }

      final isActive = (studentRows.first['is_active'] as int? ?? 0) == 1;
      if (!isActive) {
        throw const RepositoryException('Inactive students cannot receive out passes.');
      }

      final activeCount = Sqflite.firstIntValue(
        await transaction.rawQuery(
          '''
          SELECT COUNT(*) AS count
          FROM out_passes
          WHERE student_id = ? AND returned_time IS NULL
          ''',
          [studentId],
        ),
      ) ?? 0;

      if (activeCount > 0) {
        throw const RepositoryException('Student already has an active out pass.');
      }

      if (normalizedExpectedReturn != null &&
          normalizedExpectedReturn.isBefore(normalizedOutTime)) {
        throw const RepositoryException('Expected return must be after out time.');
      }

      return transaction.insert(
        'out_passes',
        OutPassRecord(
          studentId: studentId,
          reason: reason,
          outTime: normalizedOutTime,
          expectedReturnTime: normalizedExpectedReturn,
          note: note,
        ).toMap()
          ..remove('id')
          ..remove('created_at'),
      );
    });
  }

  Future<void> markReturned({
    required int outPassId,
    required DateTime returnedTime,
  }) async {
    final database = await _database.database;

    await database.transaction((transaction) async {
      final rows = await transaction.query(
        'out_passes',
        where: 'id = ?',
        whereArgs: [outPassId],
        limit: 1,
      );

      if (rows.isEmpty) {
        throw const RepositoryException('Out pass not found.');
      }

      final record = OutPassRecord.fromMap(rows.first);
      if (!record.isActive) {
        throw const RepositoryException('Return time already recorded.');
      }

      if (returnedTime.isBefore(record.outTime)) {
        throw const RepositoryException('Return time must be after out time.');
      }

      await transaction.update(
        'out_passes',
        {'returned_time': returnedTime.toIso8601String()},
        where: 'id = ?',
        whereArgs: [outPassId],
      );
    });
  }
}

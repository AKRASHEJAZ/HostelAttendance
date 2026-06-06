import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_attendance/data/models/attendance_entry_input.dart';
import 'package:hostel_attendance/data/models/attendance_filters.dart';
import 'package:hostel_attendance/data/models/attendance_status.dart';
import 'package:hostel_attendance/data/repositories/attendance_repository.dart';
import 'package:hostel_attendance/data/repositories/out_pass_repository.dart';
import 'package:hostel_attendance/data/repositories/room_repository.dart';
import 'package:hostel_attendance/data/repositories/student_repository.dart';

import '../helpers/test_database.dart';

void main() {
  late dynamic database;
  late AttendanceRepository attendanceRepository;
  late OutPassRepository outPassRepository;
  late StudentRepository studentRepository;
  late RoomRepository roomRepository;

  setUp(() {
    database = createTestDatabase();
    attendanceRepository = AttendanceRepository(database);
    outPassRepository = OutPassRepository(database);
    studentRepository = StudentRepository(database);
    roomRepository = RoomRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('getStudentsForRoomOnDate returns only active assigned students', () async {
    final roomId = await roomRepository.createRoom(name: 'Room 1', capacity: 2);
    final activeStudentId = await studentRepository.createStudent(
      name: 'Ahsan',
      registrationNo: 'REG-1',
    );
    final inactiveStudentId = await studentRepository.createStudent(
      name: 'Babar',
      registrationNo: 'REG-2',
      isActive: false,
    );

    await studentRepository.assignStudentToRoom(
      studentId: activeStudentId,
      roomId: roomId,
      startDate: DateTime(2026, 6, 1),
    );
    await studentRepository.assignStudentToRoom(
      studentId: inactiveStudentId,
      roomId: roomId,
      startDate: DateTime(2026, 6, 1),
    );

    final students = await attendanceRepository.getStudentsForRoomOnDate(
      roomId: roomId,
      date: DateTime(2026, 6, 6),
    );

    expect(students, hasLength(1));
    expect(students.single.studentId, activeStudentId);
  });

  test('getStudentsForRoomOnDate includes active out pass details', () async {
    final roomId = await roomRepository.createRoom(name: 'Room 1', capacity: 2);
    final studentId = await studentRepository.createStudent(
      name: 'Ahsan',
      registrationNo: 'REG-9',
    );

    await studentRepository.assignStudentToRoom(
      studentId: studentId,
      roomId: roomId,
      startDate: DateTime(2026, 6, 1),
    );
    await outPassRepository.createOutPass(
      studentId: studentId,
      reason: 'Medical',
      outTime: DateTime(2026, 6, 6, 9, 0),
    );

    final students = await attendanceRepository.getStudentsForRoomOnDate(
      roomId: roomId,
      date: DateTime(2026, 6, 6),
    );

    expect(students.single.hasActiveOutPass, isTrue);
    expect(students.single.activeOutPassReason, 'Medical');
  });

  test('saveDailyAttendance replaces same student record on same day', () async {
    final roomId = await roomRepository.createRoom(name: 'Room 1', capacity: 1);
    final studentId = await studentRepository.createStudent(
      name: 'Hamza',
      registrationNo: 'REG-3',
    );

    await studentRepository.assignStudentToRoom(
      studentId: studentId,
      roomId: roomId,
      startDate: DateTime(2026, 6, 1),
    );

    await attendanceRepository.saveDailyAttendance(
      roomId: roomId,
      date: DateTime(2026, 6, 6),
      records: const [
        AttendanceEntryInput(
          studentId: 1,
          status: AttendanceStatus.present,
        ),
      ],
    );

    await attendanceRepository.saveDailyAttendance(
      roomId: roomId,
      date: DateTime(2026, 6, 6),
      records: const [
        AttendanceEntryInput(
          studentId: 1,
          status: AttendanceStatus.absent,
        ),
      ],
    );

    final records = await attendanceRepository.getAttendanceByDate(
      DateTime(2026, 6, 6),
    );

    expect(records, hasLength(1));
    expect(records.single.studentId, studentId);
    expect(records.single.status, AttendanceStatus.absent);
  });

  test('history, summary, and reports reflect saved attendance', () async {
    final roomOneId = await roomRepository.createRoom(name: 'Room 1', capacity: 2);
    final roomTwoId = await roomRepository.createRoom(name: 'Room 2', capacity: 2);
    final studentOneId = await studentRepository.createStudent(
      name: 'Imran',
      registrationNo: 'REG-4',
    );
    final studentTwoId = await studentRepository.createStudent(
      name: 'Junaid',
      registrationNo: 'REG-5',
    );

    await studentRepository.assignStudentToRoom(
      studentId: studentOneId,
      roomId: roomOneId,
      startDate: DateTime(2026, 6, 1),
    );
    await studentRepository.assignStudentToRoom(
      studentId: studentTwoId,
      roomId: roomTwoId,
      startDate: DateTime(2026, 6, 1),
    );
    await outPassRepository.createOutPass(
      studentId: studentTwoId,
      reason: 'Family visit',
      outTime: DateTime(2026, 6, 6, 7, 0),
    );

    await attendanceRepository.saveDailyAttendance(
      roomId: roomOneId,
      date: DateTime(2026, 6, 6),
      records: [
        AttendanceEntryInput(
          studentId: studentOneId,
          status: AttendanceStatus.present,
        ),
      ],
    );
    await attendanceRepository.saveDailyAttendance(
      roomId: roomTwoId,
      date: DateTime(2026, 6, 6),
      records: [
        AttendanceEntryInput(
          studentId: studentTwoId,
          status: AttendanceStatus.leave,
        ),
      ],
    );

    final history = await attendanceRepository.getAttendanceHistory(
      AttendanceFilters(
        dateFrom: DateTime(2026, 6, 6),
        dateTo: DateTime(2026, 6, 6),
        roomId: roomTwoId,
      ),
    );
    expect(history, hasLength(1));
    expect(history.single.studentId, studentTwoId);
    expect(history.single.status, AttendanceStatus.leave);

    final summary = await attendanceRepository.getDashboardSummary(
      DateTime(2026, 6, 6),
    );
    expect(summary.totalRooms, 2);
    expect(summary.totalStudents, 2);
    expect(summary.assignedStudents, 2);
    expect(summary.outPassCount, 1);
    expect(summary.presentCount, 1);
    expect(summary.absentCount, 0);
    expect(summary.leaveCount, 1);

    final dailyReport = await attendanceRepository.getDailyRoomReport(
      DateTime(2026, 6, 6),
    );
    expect(dailyReport, hasLength(2));
    expect(dailyReport.first.students, isNotEmpty);

    final studentReport = await attendanceRepository.getStudentPeriodReport(
      studentId: studentTwoId,
      studentName: 'Junaid',
      registrationNo: 'REG-5',
      dateFrom: DateTime(2026, 6, 1),
      dateTo: DateTime(2026, 6, 30),
    );
    expect(studentReport, isNotNull);
    expect(studentReport!.entries, hasLength(1));
    expect(studentReport.entries.single.status, AttendanceStatus.leave);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_attendance/data/repositories/room_repository.dart';
import 'package:hostel_attendance/data/repositories/student_repository.dart';

import '../helpers/test_database.dart';

void main() {
  late dynamic database;
  late StudentRepository studentRepository;
  late RoomRepository roomRepository;

  setUp(() {
    database = createTestDatabase();
    studentRepository = StudentRepository(database);
    roomRepository = RoomRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('assignStudentToRoom closes previous active assignment', () async {
    final roomOneId = await roomRepository.createRoom(name: 'Room 1', capacity: 2);
    final roomTwoId = await roomRepository.createRoom(name: 'Room 2', capacity: 2);
    final studentId = await studentRepository.createStudent(
      name: 'Ali',
      registrationNo: 'REG-1',
    );

    await studentRepository.assignStudentToRoom(
      studentId: studentId,
      roomId: roomOneId,
      startDate: DateTime(2026, 6, 1),
    );

    await studentRepository.assignStudentToRoom(
      studentId: studentId,
      roomId: roomTwoId,
      startDate: DateTime(2026, 6, 3),
    );

    final students = await studentRepository.getStudentsWithActiveRooms();
    expect(students.single.activeRoomId, roomTwoId);
    expect(students.single.activeRoomName, 'Room 2');

    final db = await database.database;
    final assignments = await db.query(
      'room_assignments',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'id ASC',
    );

    expect(assignments, hasLength(2));
    expect(
      assignments.first['end_date'],
      DateTime(2026, 6, 2).toIso8601String(),
    );
    expect(assignments.last['end_date'], isNull);
  });

  test('assignStudentToRoom blocks assignment when room is full', () async {
    final roomId = await roomRepository.createRoom(name: 'Room 1', capacity: 1);
    final studentOneId = await studentRepository.createStudent(
      name: 'Ali',
      registrationNo: 'REG-1',
    );
    final studentTwoId = await studentRepository.createStudent(
      name: 'Bilal',
      registrationNo: 'REG-2',
    );

    await studentRepository.assignStudentToRoom(
      studentId: studentOneId,
      roomId: roomId,
      startDate: DateTime(2026, 6, 1),
    );

    expect(
      () => studentRepository.assignStudentToRoom(
        studentId: studentTwoId,
        roomId: roomId,
        startDate: DateTime(2026, 6, 1),
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('getStudentsWithActiveRooms includes unassigned students', () async {
    await studentRepository.createStudent(
      name: 'Bilal',
      registrationNo: 'REG-2',
      isActive: false,
    );

    final students = await studentRepository.getStudentsWithActiveRooms();
    expect(students, hasLength(1));
    expect(students.single.activeRoomId, isNull);
    expect(students.single.isActive, isFalse);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_attendance/data/repositories/out_pass_repository.dart';
import 'package:hostel_attendance/data/repositories/room_repository.dart';
import 'package:hostel_attendance/data/repositories/student_repository.dart';

import '../helpers/test_database.dart';

void main() {
  late dynamic database;
  late OutPassRepository outPassRepository;
  late StudentRepository studentRepository;
  late RoomRepository roomRepository;

  setUp(() {
    database = createTestDatabase();
    outPassRepository = OutPassRepository(database);
    studentRepository = StudentRepository(database);
    roomRepository = RoomRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates active out pass and lists it with student details', () async {
    final roomId = await roomRepository.createRoom(name: 'Room 1', capacity: 2);
    final studentId = await studentRepository.createStudent(
      name: 'Ali',
      registrationNo: 'REG-1',
    );
    await studentRepository.assignStudentToRoom(
      studentId: studentId,
      roomId: roomId,
      startDate: DateTime(2026, 6, 1),
    );

    await outPassRepository.createOutPass(
      studentId: studentId,
      reason: 'Market',
      outTime: DateTime(2026, 6, 6, 10, 0),
      expectedReturnTime: DateTime(2026, 6, 6, 13, 0),
    );

    final activePasses = await outPassRepository.getOutPasses(activeOnly: true);
    expect(activePasses, hasLength(1));
    expect(activePasses.single.studentName, 'Ali');
    expect(activePasses.single.roomName, 'Room 1');
    expect(activePasses.single.isActive, isTrue);
  });

  test('blocks more than one active out pass per student', () async {
    final studentId = await studentRepository.createStudent(
      name: 'Bilal',
      registrationNo: 'REG-2',
    );

    await outPassRepository.createOutPass(
      studentId: studentId,
      reason: 'Medical',
      outTime: DateTime(2026, 6, 6, 9, 0),
    );

    expect(
      () => outPassRepository.createOutPass(
        studentId: studentId,
        reason: 'Family visit',
        outTime: DateTime(2026, 6, 6, 11, 0),
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('markReturned moves pass from active list to history', () async {
    final studentId = await studentRepository.createStudent(
      name: 'Hamza',
      registrationNo: 'REG-3',
    );

    final passId = await outPassRepository.createOutPass(
      studentId: studentId,
      reason: 'Errand',
      outTime: DateTime(2026, 6, 6, 8, 0),
    );

    await outPassRepository.markReturned(
      outPassId: passId,
      returnedTime: DateTime(2026, 6, 6, 12, 0),
    );

    final activePasses = await outPassRepository.getOutPasses(activeOnly: true);
    final allPasses = await outPassRepository.getOutPasses();

    expect(activePasses, isEmpty);
    expect(allPasses, hasLength(1));
    expect(allPasses.single.returnedTime, isNotNull);
    expect(allPasses.single.isActive, isFalse);
  });
}

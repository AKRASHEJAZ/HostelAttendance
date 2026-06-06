import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_attendance/data/models/hostel_room.dart';
import 'package:hostel_attendance/data/repositories/room_repository.dart';

import '../helpers/test_database.dart';

void main() {
  late RoomRepository repository;
  late dynamic database;

  setUp(() {
    database = createTestDatabase();
    repository = RoomRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates, lists, updates, and deletes rooms', () async {
    final roomId = await repository.createRoom(
      name: ' Room 1 ',
      floor: 1,
      capacity: 4,
    );

    final rooms = await repository.getRooms();
    expect(rooms, hasLength(1));
    expect(rooms.first.name, 'Room 1');
    expect(rooms.first.floor, 1);
    expect(rooms.first.capacity, 4);

    final updated = HostelRoom(
      id: roomId,
      name: 'Room A',
      floor: 2,
      capacity: 6,
      createdAt: rooms.first.createdAt,
    );

    await repository.updateRoom(updated);

    final updatedRooms = await repository.getRooms();
    expect(updatedRooms.single.name, 'Room A');
    expect(updatedRooms.single.floor, 2);
    expect(updatedRooms.single.capacity, 6);

    await repository.deleteRoom(roomId);
    expect(await repository.getRooms(), isEmpty);
  });
}

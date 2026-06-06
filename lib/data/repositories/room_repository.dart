import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../models/hostel_room.dart';
import 'repository_exception.dart';

class RoomRepository {
  RoomRepository(this._database);

  final AppDatabase _database;

  Future<List<HostelRoom>> getRooms() async {
    final database = await _database.database;
    final rows = await database.query('rooms', orderBy: 'name ASC');
    return rows.map(HostelRoom.fromMap).toList();
  }

  Future<int> createRoom({
    required String name,
    int? floor,
    required int capacity,
  }) async {
    final database = await _database.database;

    return database.insert('rooms', {
      'name': name.trim(),
      'floor': floor,
      'capacity': capacity,
    });
  }

  Future<int> updateRoom(HostelRoom room) async {
    final database = await _database.database;
    final activeAssignments = Sqflite.firstIntValue(
      await database.rawQuery(
        '''
        SELECT COUNT(*) AS count
        FROM room_assignments
        WHERE room_id = ? AND end_date IS NULL
        ''',
        [room.id],
      ),
    ) ?? 0;

    if (room.capacity < activeAssignments) {
      throw const RepositoryException(
        'Capacity cannot be lower than current assigned students.',
      );
    }

    return database.update(
      'rooms',
      room.toMap()..remove('created_at'),
      where: 'id = ?',
      whereArgs: [room.id],
    );
  }

  Future<int> deleteRoom(int roomId) async {
    final database = await _database.database;
    return database.delete('rooms', where: 'id = ?', whereArgs: [roomId]);
  }
}

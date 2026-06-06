import 'package:flutter/foundation.dart';

import '../../../core/services/app_notification_service.dart';
import '../../../data/models/hostel_room.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../data/repositories/repository_exception.dart';

class RoomsController extends ChangeNotifier {
  RoomsController(this._repository);

  final RoomRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  List<HostelRoom> _rooms = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<HostelRoom> get rooms => _rooms;
  bool get hasRooms => _rooms.isNotEmpty;

  Future<void> loadRooms() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rooms = await _repository.getRooms();
    } catch (_) {
      _errorMessage = 'Unable to load rooms right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRoom({
    required String name,
    int? floor,
    required int capacity,
  }) async {
    try {
      await _repository.createRoom(
        name: name,
        floor: floor,
        capacity: capacity,
      );
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadRooms();
      return true;
    } on RepositoryException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Unable to create the room.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateRoom({
    required HostelRoom room,
    required String name,
    int? floor,
    required int capacity,
  }) async {
    try {
      await _repository.updateRoom(
        room.copyWith(
          name: name,
          floor: floor,
          capacity: capacity,
        ),
      );
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadRooms();
      return true;
    } on RepositoryException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Unable to update the room.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteRoom(int roomId) async {
    try {
      await _repository.deleteRoom(roomId);
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadRooms();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to delete the room.';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

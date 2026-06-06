import 'package:flutter/foundation.dart';

import '../../../core/services/app_notification_service.dart';
import '../../../data/models/hostel_room.dart';
import '../../../data/models/student_list_item.dart';
import '../../../data/models/student_record.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../data/repositories/repository_exception.dart';
import '../../../data/repositories/student_repository.dart';

class StudentsController extends ChangeNotifier {
  StudentsController(this._studentRepository, this._roomRepository);

  final StudentRepository _studentRepository;
  final RoomRepository _roomRepository;

  bool _isLoading = false;
  String? _errorMessage;
  List<StudentListItem> _students = const [];
  List<HostelRoom> _rooms = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<StudentListItem> get students => _students;
  List<HostelRoom> get rooms => _rooms;
  bool get hasStudents => _students.isNotEmpty;
  bool get hasRooms => _rooms.isNotEmpty;

  Future<void> loadData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _studentRepository.getStudentsWithActiveRooms(),
        _roomRepository.getRooms(),
      ]);

      _students = results[0] as List<StudentListItem>;
      _rooms = results[1] as List<HostelRoom>;
    } catch (_) {
      _errorMessage = 'Unable to load students right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createStudent({
    required String name,
    required String registrationNo,
    String? phone,
    bool isActive = true,
  }) async {
    try {
      await _studentRepository.createStudent(
        name: name,
        registrationNo: registrationNo,
        phone: phone,
        isActive: isActive,
      );
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadData();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to create the student.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStudent(StudentRecord student) async {
    try {
      await _studentRepository.updateStudent(student);
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadData();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to update the student.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteStudent(int studentId) async {
    try {
      await _studentRepository.deleteStudent(studentId);
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadData();
      return true;
    } catch (_) {
      _errorMessage = 'Unable to delete the student.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> assignStudentToRoom({
    required int studentId,
    required int roomId,
    required DateTime startDate,
  }) async {
    try {
      await _studentRepository.assignStudentToRoom(
        studentId: studentId,
        roomId: roomId,
        startDate: startDate,
      );
      await AppNotificationService.instance.syncDailyAttendanceReminder();
      await loadData();
      return true;
    } on RepositoryException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Unable to assign the student to a room.';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

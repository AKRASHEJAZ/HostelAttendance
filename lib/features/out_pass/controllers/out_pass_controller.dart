import 'package:flutter/foundation.dart';

import '../../../core/services/app_notification_service.dart';
import '../../../data/models/out_pass_list_item.dart';
import '../../../data/models/student_list_item.dart';
import '../../../data/repositories/out_pass_repository.dart';
import '../../../data/repositories/repository_exception.dart';
import '../../../data/repositories/student_repository.dart';

class OutPassController extends ChangeNotifier {
  OutPassController(this._outPassRepository, this._studentRepository);

  final OutPassRepository _outPassRepository;
  final StudentRepository _studentRepository;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  List<OutPassListItem> _activePasses = const [];
  List<OutPassListItem> _history = const [];
  List<StudentListItem> _students = const [];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  List<OutPassListItem> get activePasses => _activePasses;
  List<OutPassListItem> get history => _history;
  List<StudentListItem> get students => _students;
  bool get hasActivePasses => _activePasses.isNotEmpty;
  bool get hasHistory => _history.isNotEmpty;
  bool get hasAvailableStudents => _students.isNotEmpty;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _outPassRepository.getOutPasses(activeOnly: true),
        _outPassRepository.getOutPasses(),
        _studentRepository.getStudentsWithActiveRooms(),
      ]);

      _activePasses = results[0] as List<OutPassListItem>;
      final allPasses = results[1] as List<OutPassListItem>;
      _history = allPasses.where((pass) => !pass.isActive).toList();

      final students = results[2] as List<StudentListItem>;
      final activeStudentIds = _activePasses.map((pass) => pass.studentId).toSet();
      _students = students
          .where((student) => student.isActive && !activeStudentIds.contains(student.id))
          .toList();
    } catch (_) {
      _errorMessage = 'Unable to load out passes.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createOutPass({
    required int studentId,
    required String reason,
    required DateTime outTime,
    DateTime? expectedReturnTime,
    String? note,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _outPassRepository.createOutPass(
        studentId: studentId,
        reason: reason,
        outTime: outTime,
        expectedReturnTime: expectedReturnTime,
        note: note,
      );
      await AppNotificationService.instance.syncOutPassReminders();
      await load();
      return true;
    } on RepositoryException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Unable to create out pass.';
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> markReturned({
    required int outPassId,
    required DateTime returnedTime,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _outPassRepository.markReturned(
        outPassId: outPassId,
        returnedTime: returnedTime,
      );
      await AppNotificationService.instance.cancelOutPassReminder(outPassId);
      await AppNotificationService.instance.syncOutPassReminders();
      await load();
      return true;
    } on RepositoryException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Unable to update out pass.';
      notifyListeners();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

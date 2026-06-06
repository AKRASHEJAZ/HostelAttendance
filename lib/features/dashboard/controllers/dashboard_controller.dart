import 'package:flutter/foundation.dart';

import '../../../data/models/dashboard_summary.dart';
import '../../../data/repositories/attendance_repository.dart';

class DashboardController extends ChangeNotifier {
  DashboardController(this._attendanceRepository);

  final AttendanceRepository _attendanceRepository;

  bool _isLoading = false;
  String? _errorMessage;
  DateTime _selectedDate = _normalizeDate(DateTime.now());
  DashboardSummary? _summary;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get selectedDate => _selectedDate;
  DashboardSummary? get summary => _summary;

  Future<void> loadSummary({DateTime? date}) async {
    _isLoading = true;
    _errorMessage = null;
    if (date != null) {
      _selectedDate = _normalizeDate(date);
    }
    notifyListeners();

    try {
      _summary = await _attendanceRepository.getDashboardSummary(_selectedDate);
    } catch (_) {
      _errorMessage = 'Unable to load dashboard summary right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

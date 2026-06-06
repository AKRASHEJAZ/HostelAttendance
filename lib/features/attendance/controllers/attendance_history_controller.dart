import 'package:flutter/foundation.dart';

import '../../../data/models/attendance_filters.dart';
import '../../../data/models/attendance_history_entry.dart';
import '../../../data/models/attendance_status.dart';
import '../../../data/models/hostel_room.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/room_repository.dart';

class AttendanceHistoryController extends ChangeNotifier {
  AttendanceHistoryController(this._attendanceRepository, this._roomRepository);

  final AttendanceRepository _attendanceRepository;
  final RoomRepository _roomRepository;

  bool _isLoading = false;
  String? _errorMessage;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  int? _selectedRoomId;
  AttendanceStatus? _selectedStatus;
  String _studentQuery = '';
  List<HostelRoom> _rooms = const [];
  List<AttendanceHistoryEntry> _entries = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get dateFrom => _dateFrom;
  DateTime? get dateTo => _dateTo;
  int? get selectedRoomId => _selectedRoomId;
  AttendanceStatus? get selectedStatus => _selectedStatus;
  String get studentQuery => _studentQuery;
  List<HostelRoom> get rooms => _rooms;
  List<AttendanceHistoryEntry> get entries => _entries;
  bool get hasEntries => _entries.isNotEmpty;

  Future<void> loadInitial() async {
    final today = _normalizeDate(DateTime.now());
    _dateFrom ??= today;
    _dateTo ??= today;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _rooms = await _roomRepository.getRooms();
      await _loadHistoryEntries();
    } catch (_) {
      _errorMessage = 'Unable to load attendance history right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> applyFilters() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadHistoryEntries();
    } catch (_) {
      _errorMessage = 'Unable to apply attendance history filters.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setDateFrom(DateTime? value) {
    _dateFrom = value == null ? null : _normalizeDate(value);
    notifyListeners();
  }

  void setDateTo(DateTime? value) {
    _dateTo = value == null ? null : _normalizeDate(value);
    notifyListeners();
  }

  void setRoomId(int? value) {
    _selectedRoomId = value;
    notifyListeners();
  }

  void setStatus(AttendanceStatus? value) {
    _selectedStatus = value;
    notifyListeners();
  }

  void setStudentQuery(String value) {
    _studentQuery = value.trim();
    notifyListeners();
  }

  Future<void> useSingleDate(DateTime date) async {
    final normalized = _normalizeDate(date);
    _dateFrom = normalized;
    _dateTo = normalized;
    await applyFilters();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _loadHistoryEntries() async {
    final filters = AttendanceFilters(
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      roomId: _selectedRoomId,
      status: _selectedStatus,
    );

    final results = await _attendanceRepository.getAttendanceHistory(filters);
    final query = _studentQuery.toLowerCase();

    _entries = results.where((entry) {
      if (query.isEmpty) {
        return true;
      }

      return entry.studentName.toLowerCase().contains(query) ||
          entry.registrationNo.toLowerCase().contains(query);
    }).toList();
  }

  static DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}

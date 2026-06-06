import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../data/db/app_database.dart';
import '../../data/models/out_pass_list_item.dart';
import '../../data/repositories/attendance_repository.dart';
import '../../data/repositories/out_pass_repository.dart';

class AppNotificationService {
  AppNotificationService._();

  static final AppNotificationService instance = AppNotificationService._();

  static const int _attendanceReminderId = 10;
  static const int _outPassIdOffset = 100000;
  static const String _attendanceChannelId = 'attendance-reminders';
  static const String _outPassChannelId = 'out-pass-reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final AttendanceRepository _attendanceRepository =
      AttendanceRepository(AppDatabase.instance);
  final OutPassRepository _outPassRepository =
      OutPassRepository(AppDatabase.instance);

  Future<void>? _initialization;

  bool get _supportsNotifications =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> initialize() {
    return _initialization ??= _initializeInternal();
  }

  Future<void> syncAll() async {
    await initialize();
    if (!_supportsNotifications) {
      return;
    }

    await Future.wait([
      syncDailyAttendanceReminder(),
      syncOutPassReminders(),
    ]);
  }

  Future<void> syncDailyAttendanceReminder() async {
    await initialize();
    if (!_supportsNotifications) {
      return;
    }

    final now = DateTime.now();
    final today = _normalizeDate(now);
    final todayAtNoon = DateTime(today.year, today.month, today.day, 12);
    final isPendingToday =
        await _attendanceRepository.hasPendingAttendanceForDate(today);
    final scheduledFor = now.isBefore(todayAtNoon) && isPendingToday
        ? todayAtNoon
        : todayAtNoon.add(const Duration(days: 1));

    await _plugin.cancel(id: _attendanceReminderId);
    await _plugin.zonedSchedule(
      id: _attendanceReminderId,
      title: 'Attendance pending',
      body: 'Review and complete today\'s attendance.',
      scheduledDate: _toUtcSchedule(scheduledFor),
      notificationDetails: _attendanceNotificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'attendance-reminder',
    );
  }

  Future<void> syncOutPassReminders() async {
    await initialize();
    if (!_supportsNotifications) {
      return;
    }

    final activePasses = await _outPassRepository.getOutPasses(activeOnly: true);
    final desiredIds = <int>{};

    for (final pass in activePasses) {
      final expectedReturnTime = pass.expectedReturnTime;
      if (expectedReturnTime == null || !expectedReturnTime.isAfter(DateTime.now())) {
        continue;
      }

      final notificationId = _outPassNotificationId(pass.id);
      desiredIds.add(notificationId);
      await _plugin.zonedSchedule(
        id: notificationId,
        title: 'Out pass overdue',
        body: _buildOutPassMessage(pass),
        scheduledDate: _toUtcSchedule(expectedReturnTime),
        notificationDetails: _outPassNotificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'out-pass:${pass.id}',
      );
    }

    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (_isOutPassNotification(request.id) && !desiredIds.contains(request.id)) {
        await _plugin.cancel(id: request.id);
      }
    }
  }

  Future<void> cancelOutPassReminder(int outPassId) async {
    await initialize();
    if (!_supportsNotifications) {
      return;
    }

    await _plugin.cancel(id: _outPassNotificationId(outPassId));
  }

  Future<void> _initializeInternal() async {
    if (!_supportsNotifications) {
      return;
    }

    tz.initializeTimeZones();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings: initializationSettings,
    );

    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidImplementation?.createNotificationChannel(
      const AndroidNotificationChannel(
        _attendanceChannelId,
        'Attendance reminders',
        description: 'Daily reminders for pending attendance.',
        importance: Importance.high,
      ),
    );
    await androidImplementation?.createNotificationChannel(
      const AndroidNotificationChannel(
        _outPassChannelId,
        'Out pass reminders',
        description: 'Alerts when out pass return time is over.',
        importance: Importance.high,
      ),
    );
    await androidImplementation?.requestNotificationsPermission();
  }

  NotificationDetails get _attendanceNotificationDetails =>
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _attendanceChannelId,
          'Attendance reminders',
          channelDescription: 'Daily reminders for pending attendance.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  NotificationDetails get _outPassNotificationDetails =>
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _outPassChannelId,
          'Out pass reminders',
          channelDescription: 'Alerts when out pass return time is over.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

  tz.TZDateTime _toUtcSchedule(DateTime value) {
    return tz.TZDateTime.from(value.toUtc(), tz.UTC);
  }

  int _outPassNotificationId(int outPassId) => _outPassIdOffset + outPassId;

  bool _isOutPassNotification(int id) => id >= _outPassIdOffset;

  String _buildOutPassMessage(OutPassListItem pass) {
    final roomName = pass.roomName == null ? '' : ' • ${pass.roomName}';
    return '${pass.studentName}$roomName is due back now.';
  }

  DateTime _normalizeDate(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }
}

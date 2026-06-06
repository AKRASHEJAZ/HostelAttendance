import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state_card.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/app_section_card.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/room_repository.dart';
import '../controllers/attendance_rooms_controller.dart';
import '../models/attendance_room_list_item.dart';
import 'attendance_history_screen.dart';
import 'attendance_room_detail_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late final AttendanceRoomsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AttendanceRoomsController(
      AttendanceRepository(AppDatabase.instance),
      RoomRepository(AppDatabase.instance),
    );
    _controller.loadRooms();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance'),
        actions: [
          const ThemeModeButton(),
          IconButton(
            tooltip: 'Choose date',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
          ),
          IconButton(
            tooltip: 'View history',
            onPressed: _openHistory,
            icon: const Icon(Icons.history_outlined),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: () => _controller.loadRooms(date: _controller.selectedDate),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                const AppEntrance(
                  child: AppPageHeader(
                    title: 'Attendance',
                  ),
                ),
                const SizedBox(height: 20),
                AppEntrance(
                  delay: const Duration(milliseconds: 50),
                  child: AppSectionCard(
                    title: 'Date',
                    subtitle: _formatDate(_controller.selectedDate),
                    trailing: TextButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: const Text('Change'),
                    ),
                  ),
                ),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AppEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _AttendanceRoomsErrorBanner(
                      message: _controller.errorMessage!,
                      onDismiss: _controller.clearError,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (_controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (!_controller.hasRooms)
                  AppEntrance(
                    delay: const Duration(milliseconds: 110),
                    child: const AppEmptyStateCard(
                      icon: Icons.meeting_room_outlined,
                      title: 'No rooms',
                    ),
                  )
                else
                  ..._controller.rooms.asMap().entries.map(
                        (entry) => AppEntrance(
                          delay: Duration(milliseconds: 80 + (entry.key * 20)),
                          child: _buildRoomCard(entry.value),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoomCard(AttendanceRoomListItem room) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppPanel(
        padding: const EdgeInsets.all(18),
        child: InkWell(
          onTap: () => _openRoom(room),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.roomName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text('${room.totalStudents} students • ${room.markedStudents} marked'),
                    const SizedBox(height: 6),
                    Text(
                      'P ${room.presentCount} • A ${room.absentCount} • L ${room.leaveCount}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.72),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Icon(
                    room.isFullyMarked ? Icons.check_circle_outline : Icons.edit_outlined,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    room.isFullyMarked ? 'View' : 'Mark',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) {
      return;
    }

    await _controller.loadRooms(date: picked);
  }

  Future<void> _openRoom(AttendanceRoomListItem room) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AttendanceRoomDetailScreen(
          roomId: room.roomId,
          roomName: room.roomName,
          selectedDate: _controller.selectedDate,
        ),
      ),
    );

    if (!mounted) {
      return;
    }

    await _controller.loadRooms(date: _controller.selectedDate);
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AttendanceHistoryScreen(),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _AttendanceRoomsErrorBanner extends StatelessWidget {
  const _AttendanceRoomsErrorBanner({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.error_outline),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

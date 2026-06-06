import 'package:flutter/material.dart';

import '../../../core/widgets/app_grid.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/attendance_status.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../controllers/attendance_room_detail_controller.dart';
import '../models/attendance_student_state.dart';

class AttendanceRoomDetailScreen extends StatefulWidget {
  const AttendanceRoomDetailScreen({
    super.key,
    required this.roomId,
    required this.roomName,
    required this.selectedDate,
  });

  final int roomId;
  final String roomName;
  final DateTime selectedDate;

  @override
  State<AttendanceRoomDetailScreen> createState() =>
      _AttendanceRoomDetailScreenState();
}

class _AttendanceRoomDetailScreenState extends State<AttendanceRoomDetailScreen> {
  late final AttendanceRoomDetailController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AttendanceRoomDetailController(
      AttendanceRepository(AppDatabase.instance),
      roomId: widget.roomId,
      roomName: widget.roomName,
      selectedDate: widget.selectedDate,
    );
    _controller.load();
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
        title: Text(widget.roomName),
        actions: const [
          ThemeModeButton(),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                AppEntrance(
                  child: AppPageHeader(
                    title: widget.roomName,
                    subtitle: _formatDate(widget.selectedDate),
                  ),
                ),
                const SizedBox(height: 20),
                AppEntrance(
                  delay: const Duration(milliseconds: 50),
                  child: _RoomSummaryCard(controller: _controller),
                ),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AppEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _RoomAttendanceErrorBanner(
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
                else
                  ..._controller.students.asMap().entries.map(
                        (entry) => AppEntrance(
                          delay: Duration(milliseconds: 80 + (entry.key * 20)),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _RoomStudentCard(
                              state: entry.value,
                              onStatusChanged: (status) {
                                _controller.updateStatus(
                                  studentId: entry.value.student.studentId,
                                  status: status,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return FloatingActionButton.extended(
            heroTag: 'attendance_save_fab',
            onPressed: _controller.isLoading || _controller.isSaving || !_controller.hasStudents
                ? null
                : _save,
            icon: _controller.isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_controller.isSaving ? 'Saving...' : 'Save attendance'),
          );
        },
      ),
    );
  }

  Future<void> _save() async {
    final success = await _controller.save();
    if (!mounted) {
      return;
    }
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendance saved.')),
      );
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _RoomSummaryCard extends StatelessWidget {
  const _RoomSummaryCard({
    required this.controller,
  });

  final AttendanceRoomDetailController controller;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.all(14),
      child: AppGrid(
        minTileWidth: 100,
        spacing: 10,
        childAspectRatio: 1.55,
        children: [
          _RoomSummaryChip(label: 'Total', value: controller.totalStudents.toString()),
          _RoomSummaryChip(label: 'Present', value: controller.presentCount.toString()),
          _RoomSummaryChip(label: 'Absent', value: controller.absentCount.toString()),
          _RoomSummaryChip(label: 'Leave', value: controller.leaveCount.toString()),
        ],
      ),
    );
  }
}

class _RoomSummaryChip extends StatelessWidget {
  const _RoomSummaryChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      shadowOffset: const Offset(4, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Text('$label: $value'),
    );
  }
}

class _RoomStudentCard extends StatelessWidget {
  const _RoomStudentCard({
    required this.state,
    required this.onStatusChanged,
  });

  final AttendanceStudentState state;
  final ValueChanged<AttendanceStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final buttonColor = _statusColor(context, state.status);
    final buttonText = _statusLabel(state.status);

    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.student.studentName,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            state.student.registrationNo,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color:
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                ),
          ),
          if (state.student.hasActiveOutPass) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.secondary,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    'Out Pass',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              state.student.activeOutPassReason!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.72),
                  ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              child: ElevatedButton(
                onPressed: () => onStatusChanged(_nextStatus(state.status)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: _statusForeground(buttonColor),
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                ),
                child: Text(buttonText),
              ),
            ),
          ),
        ],
      ),
    );
  }

  AttendanceStatus _nextStatus(AttendanceStatus current) {
    switch (current) {
      case AttendanceStatus.present:
        return AttendanceStatus.absent;
      case AttendanceStatus.absent:
        return AttendanceStatus.leave;
      case AttendanceStatus.leave:
        return AttendanceStatus.present;
    }
  }

  String _statusLabel(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.leave:
        return 'Leave';
    }
  }

  Color _statusColor(BuildContext context, AttendanceStatus status) {
    final colors = Theme.of(context).colorScheme;
    switch (status) {
      case AttendanceStatus.present:
        return colors.primary;
      case AttendanceStatus.absent:
        return colors.surface;
      case AttendanceStatus.leave:
        return colors.secondary;
    }
  }

  Color _statusForeground(Color backgroundColor) {
    final brightness = ThemeData.estimateBrightnessForColor(backgroundColor);
    return brightness == Brightness.dark ? Colors.white : Colors.black;
  }
}

class _RoomAttendanceErrorBanner extends StatelessWidget {
  const _RoomAttendanceErrorBanner({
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

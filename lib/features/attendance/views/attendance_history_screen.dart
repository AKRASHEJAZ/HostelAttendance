import 'package:flutter/material.dart';

import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_empty_state_card.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/attendance_history_entry.dart';
import '../../../data/models/attendance_status.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../../../data/repositories/room_repository.dart';
import '../controllers/attendance_history_controller.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  late final AttendanceHistoryController _controller;
  late final TextEditingController _studentSearchController;

  @override
  void initState() {
    super.initState();
    _controller = AttendanceHistoryController(
      AttendanceRepository(AppDatabase.instance),
      RoomRepository(AppDatabase.instance),
    );
    _studentSearchController = TextEditingController();
    _controller.loadInitial();
  }

  @override
  void dispose() {
    _studentSearchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _controller.applyFilters,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                const AppEntrance(
                  child: AppPageHeader(
                    title: 'History',
                  ),
                ),
                const SizedBox(height: 20),
                AppEntrance(
                  delay: const Duration(milliseconds: 50),
                  child: _AttendanceHistoryFilterCard(
                    controller: _controller,
                    studentSearchController: _studentSearchController,
                    onPickDateFrom: _pickDateFrom,
                    onPickDateTo: _pickDateTo,
                    onApplyFilters: _controller.applyFilters,
                  ),
                ),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AppEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _HistoryErrorBanner(
                      message: _controller.errorMessage!,
                      onDismiss: _controller.clearError,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (_controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (!_controller.hasEntries)
                  AppEntrance(
                    delay: Duration(milliseconds: 110),
                    child: AppEmptyStateCard(
                      icon: Icons.history_toggle_off_outlined,
                      title: 'No records',
                    ),
                  )
                else
                  ..._controller.entries.asMap().entries.map(
                        (entry) => AppEntrance(
                          delay: Duration(milliseconds: 90 + (entry.key * 16)),
                          child: _buildHistoryCard(entry.value),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(AttendanceHistoryEntry entry) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppPanel(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.studentName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                _StatusBadge(status: entry.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${entry.registrationNo} • ${entry.roomName}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.72),
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Date: ${_formatDate(entry.date)} • Saved: ${_formatDateTime(entry.markedAt)}',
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
    );
  }

  Future<void> _pickDateFrom() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.dateFrom ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _controller.setDateFrom(picked);
    }
  }

  Future<void> _pickDateTo() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _controller.dateTo ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      _controller.setDateTo(picked);
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  String _formatDateTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '${_formatDate(dateTime)} $hour:$minute';
  }
}

class _AttendanceHistoryFilterCard extends StatelessWidget {
  const _AttendanceHistoryFilterCard({
    required this.controller,
    required this.studentSearchController,
    required this.onPickDateFrom,
    required this.onPickDateTo,
    required this.onApplyFilters,
  });

  final AttendanceHistoryController controller;
  final TextEditingController studentSearchController;
  final VoidCallback onPickDateFrom;
  final VoidCallback onPickDateTo;
  final Future<void> Function() onApplyFilters;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'History filters',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HistoryDateButton(
                  label: 'From',
                  value: _formatDate(controller.dateFrom),
                  onTap: onPickDateFrom,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HistoryDateButton(
                  label: 'To',
                  value: _formatDate(controller.dateTo),
                  onTap: onPickDateTo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int?>(
            initialValue: controller.selectedRoomId,
            decoration: const InputDecoration(labelText: 'Room'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All rooms'),
              ),
              ...controller.rooms.map(
                (room) => DropdownMenuItem<int?>(
                  value: room.id,
                  child: Text(room.name),
                ),
              ),
            ],
            onChanged: controller.setRoomId,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AttendanceStatus?>(
            initialValue: controller.selectedStatus,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const [
              DropdownMenuItem<AttendanceStatus?>(
                value: null,
                child: Text('All statuses'),
              ),
              DropdownMenuItem(
                value: AttendanceStatus.present,
                child: Text('Present'),
              ),
              DropdownMenuItem(
                value: AttendanceStatus.absent,
                child: Text('Absent'),
              ),
              DropdownMenuItem(
                value: AttendanceStatus.leave,
                child: Text('Leave'),
              ),
            ],
            onChanged: controller.setStatus,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: studentSearchController,
            decoration: const InputDecoration(
              labelText: 'Student search',
              hintText: 'Name or registration number',
            ),
            onChanged: controller.setStudentQuery,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton(
                onPressed: onApplyFilters,
                child: const Text('Apply filters'),
              ),
              OutlinedButton(
                onPressed: () {
                  studentSearchController.clear();
                  controller
                    ..setDateFrom(null)
                    ..setDateTo(null)
                    ..setRoomId(null)
                    ..setStatus(null)
                    ..setStudentQuery('');
                  onApplyFilters();
                },
                child: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) {
      return 'Not set';
    }
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _HistoryDateButton extends StatelessWidget {
  const _HistoryDateButton({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.zero,
      child: AppPanel(
        shadowOffset: const Offset(4, 4),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Text(value),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.status,
  });

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      shadowOffset: const Offset(3, 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Text(
        switch (status) {
          AttendanceStatus.present => 'Present',
          AttendanceStatus.absent => 'Absent',
          AttendanceStatus.leave => 'Leave',
        },
      ),
    );
  }
}

class _HistoryErrorBanner extends StatelessWidget {
  const _HistoryErrorBanner({
    required this.message,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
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
      ),
    );
  }
}

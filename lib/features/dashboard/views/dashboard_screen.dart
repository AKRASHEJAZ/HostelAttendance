import 'package:flutter/material.dart';

import '../../../core/widgets/app_grid.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../../../data/db/app_database.dart';
import '../../../data/repositories/attendance_repository.dart';
import '../controllers/dashboard_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = DashboardController(
      AttendanceRepository(AppDatabase.instance),
    );
    _controller.loadSummary();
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
        title: const Text('Dashboard'),
        actions: [
          const ThemeModeButton(),
          IconButton(
            tooltip: 'Choose date',
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final summary = _controller.summary;

          return RefreshIndicator(
            onRefresh: () => _controller.loadSummary(date: _controller.selectedDate),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                const AppEntrance(
                  child: AppPageHeader(
                    title: 'Overview',
                  ),
                ),
                const SizedBox(height: 20),
                AppEntrance(
                  delay: const Duration(milliseconds: 50),
                  child: _DashboardDateCard(
                    selectedDate: _controller.selectedDate,
                    onPickDate: _pickDate,
                  ),
                ),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AppEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _DashboardErrorBanner(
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
                else if (summary != null) ...[
                  AppEntrance(
                    delay: const Duration(milliseconds: 110),
                    child: AppGrid(
                      minTileWidth: 110,
                      childAspectRatio: 1.18,
                      children: [
                        _DashboardMetricCard(
                          label: 'Total rooms',
                          value: summary.totalRooms.toString(),
                        ),
                        _DashboardMetricCard(
                          label: 'Total students',
                          value: summary.totalStudents.toString(),
                        ),
                        _DashboardMetricCard(
                          label: 'Assigned',
                          value: summary.assignedStudents.toString(),
                        ),
                        _DashboardMetricCard(
                          label: 'Out pass',
                          value: summary.outPassCount.toString(),
                        ),
                        _DashboardMetricCard(
                          label: 'Present',
                          value: summary.presentCount.toString(),
                        ),
                        _DashboardMetricCard(
                          label: 'Absent',
                          value: summary.absentCount.toString(),
                        ),
                        _DashboardMetricCard(
                          label: 'Leave',
                          value: summary.leaveCount.toString(),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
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

    await _controller.loadSummary(date: picked);
  }
}

class _DashboardDateCard extends StatelessWidget {
  const _DashboardDateCard({
    required this.selectedDate,
    required this.onPickDate,
  });

  final DateTime selectedDate;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.zero,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stackAction = constraints.maxWidth < 300;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                if (stackAction) ...[
                  Text(_formatDate(selectedDate)),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onPickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: const Text('Change'),
                    ),
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(child: Text(_formatDate(selectedDate))),
                      const SizedBox(width: 12),
                      TextButton.icon(
                        onPressed: onPickDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: const Text('Change'),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _DashboardMetricCard extends StatelessWidget {
  const _DashboardMetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardErrorBanner extends StatelessWidget {
  const _DashboardErrorBanner({required this.message, required this.onDismiss});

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
          IconButton(onPressed: onDismiss, icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}

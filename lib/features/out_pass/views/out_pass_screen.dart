import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state_card.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/out_pass_list_item.dart';
import '../../../data/models/student_list_item.dart';
import '../../../data/repositories/out_pass_repository.dart';
import '../../../data/repositories/student_repository.dart';
import '../controllers/out_pass_controller.dart';
import 'out_pass_form_dialog.dart';
import 'return_time_dialog.dart';

class OutPassScreen extends StatefulWidget {
  const OutPassScreen({super.key});

  @override
  State<OutPassScreen> createState() => _OutPassScreenState();
}

class _OutPassScreenState extends State<OutPassScreen> {
  late final OutPassController _controller;
  late final StudentRepository _studentRepository;
  late final OutPassRepository _outPassRepository;

  @override
  void initState() {
    super.initState();
    _studentRepository = StudentRepository(AppDatabase.instance);
    _outPassRepository = OutPassRepository(AppDatabase.instance);
    _controller = OutPassController(
      _outPassRepository,
      _studentRepository,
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
        title: const Text('Out Pass'),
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                const AppEntrance(
                  child: AppPageHeader(title: 'Out Pass'),
                ),
                const SizedBox(height: 20),
                if (_controller.errorMessage != null) ...[
                  AppEntrance(
                    delay: const Duration(milliseconds: 50),
                    child: _OutPassErrorBanner(
                      message: _controller.errorMessage!,
                      onDismiss: _controller.clearError,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  AppEntrance(
                    delay: const Duration(milliseconds: 70),
                    child: _SectionLabel(
                      title: 'Active',
                      count: _controller.activePasses.length,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_controller.hasActivePasses)
                    const AppEmptyStateCard(
                      icon: Icons.login_outlined,
                      title: 'No active passes',
                    )
                  else
                    ..._controller.activePasses.asMap().entries.map(
                          (entry) => AppEntrance(
                            delay: Duration(milliseconds: 90 + (entry.key * 20)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _OutPassCard(
                                item: entry.value,
                                showReturnAction: true,
                                onReturn: () => _markReturned(entry.value),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 20),
                  AppEntrance(
                    delay: const Duration(milliseconds: 110),
                    child: _SectionLabel(
                      title: 'History',
                      count: _controller.history.length,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_controller.hasHistory)
                    const AppEmptyStateCard(
                      icon: Icons.history_outlined,
                      title: 'No history',
                    )
                  else
                    ..._controller.history.take(20).toList().asMap().entries.map(
                          (entry) => AppEntrance(
                            delay: Duration(milliseconds: 130 + (entry.key * 16)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _OutPassCard(item: entry.value),
                            ),
                          ),
                        ),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'out_pass_add_fab',
        onPressed: () async {
          if (_controller.isLoading || _controller.isSaving) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please wait...')),
              );
            }
            return;
          }

          await _handleAddPass();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add pass'),
      ),
    );
  }

  Future<void> _handleAddPass() async {
    if (!mounted) {
      return;
    }

    final availableStudents = await _loadAvailableStudentsForDialog();

    if (!mounted) {
      return;
    }

    if (availableStudents.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No eligible students available.')),
      );
      return;
    }

    await _openCreateOutPassDialog(availableStudents);
  }

  Future<List<StudentListItem>> _loadAvailableStudentsForDialog() async {
    try {
      final results = await Future.wait([
        _studentRepository.getStudentsWithActiveRooms(),
        _outPassRepository.getOutPasses(activeOnly: true),
      ]);

      final students = results[0] as List<StudentListItem>;
      final activePasses = results[1] as List<OutPassListItem>;
      final activeStudentIds = activePasses.map((pass) => pass.studentId).toSet();
      final eligibleStudents = students
          .where(
            (student) => student.isActive && !activeStudentIds.contains(student.id),
          )
          .toList();

      return eligibleStudents;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _openCreateOutPassDialog(List<StudentListItem> students) async {
    final result = await showDialog<OutPassFormResult>(
      context: context,
      builder: (context) => OutPassFormDialog(students: students),
    );

    if (result == null) {
      return;
    }

    final success = await _controller.createOutPass(
      studentId: result.studentId,
      reason: result.reason,
      outTime: result.outTime,
      expectedReturnTime: result.expectedReturnTime,
      note: result.note,
    );

    if (!mounted || !success) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Out pass saved.')));
  }

  Future<void> _markReturned(OutPassListItem item) async {
    final returnedTime = await showDialog<DateTime>(
      context: context,
      builder: (context) => ReturnTimeDialog(outTime: item.outTime),
    );

    if (returnedTime == null) {
      return;
    }

    final success = await _controller.markReturned(
      outPassId: item.id,
      returnedTime: returnedTime,
    );

    if (!mounted || !success) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Return time saved.')));
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    required this.count,
  });

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 8),
        Text(
          count.toString(),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _OutPassCard extends StatelessWidget {
  const _OutPassCard({
    required this.item,
    this.showReturnAction = false,
    this.onReturn,
  });

  final OutPassListItem item;
  final bool showReturnAction;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      item.registrationNo,
      if (item.roomName != null) item.roomName!,
    ];

    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.studentName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      details.join(' • '),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.72),
                          ),
                    ),
                  ],
                ),
              ),
              _PassBadge(isActive: item.isActive),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            item.reason,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Out ${_formatDateTime(item.outTime)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (item.expectedReturnTime != null) ...[
            const SizedBox(height: 4),
            Text(
              'Expected ${_formatDateTime(item.expectedReturnTime!)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (item.returnedTime != null) ...[
            const SizedBox(height: 4),
            Text(
              'Returned ${_formatDateTime(item.returnedTime!)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (item.note != null && item.note!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.note!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (showReturnAction) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onReturn,
                icon: const Icon(Icons.login_outlined),
                label: const Text('Mark returned'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$month-$day $hour:$minute';
  }
}

class _PassBadge extends StatelessWidget {
  const _PassBadge({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2),
      ),
      child: Text(isActive ? 'Out' : 'Returned'),
    );
  }
}

class _OutPassErrorBanner extends StatelessWidget {
  const _OutPassErrorBanner({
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
          IconButton(onPressed: onDismiss, icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}

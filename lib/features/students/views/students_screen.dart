import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state_card.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../data/db/app_database.dart';
import '../../../data/models/student_list_item.dart';
import '../../../data/models/student_record.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../controllers/students_controller.dart';
import 'assign_room_dialog.dart';
import 'student_form_dialog.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  late final StudentsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = StudentsController(
      StudentRepository(AppDatabase.instance),
      RoomRepository(AppDatabase.instance),
    );
    _controller.loadData();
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
        title: const Text('Students'),
        actions: [
          const ThemeModeButton(),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _controller.loadData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                const AppEntrance(
                  child: AppPageHeader(
                    title: 'Students',
                  ),
                ),
                const SizedBox(height: 20),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AppEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _StudentErrorBanner(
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
                else if (!_controller.hasStudents)
                  AppEntrance(
                    delay: const Duration(milliseconds: 110),
                    child: const AppEmptyStateCard(
                      icon: Icons.people_outline,
                      title: 'No students',
                    ),
                  )
                else
                  ..._controller.students.asMap().entries.map(
                        (entry) => AppEntrance(
                          delay: Duration(milliseconds: 80 + (entry.key * 20)),
                          child: _buildStudentCard(entry.value),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'students_add_fab',
        onPressed: _openCreateStudentDialog,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add student'),
      ),
    );
  }

  Widget _buildStudentCard(StudentListItem student) {
    final detailParts = <String>[
      student.registrationNo,
      if (student.phone != null && student.phone!.isNotEmpty) student.phone!,
      student.isActive ? 'Active' : 'Inactive',
    ];

    final assignmentText = student.hasActiveRoom
        ? student.activeRoomName!
        : 'Unassigned';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppPanel(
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
                        student.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        detailParts.join(' • '),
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
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'assign':
                        _openAssignRoomDialog(student);
                      case 'edit':
                        _openEditStudentDialog(student);
                      case 'delete':
                        _confirmDeleteStudent(student);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'assign',
                      child: Text('Assign room'),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
              Text(
                assignmentText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              ),
            if (student.assignmentStartDate != null) ...[
              const SizedBox(height: 4),
              Text(
                _formatDate(student.assignmentStartDate!),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.72),
                    ),
              ),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed:
                  _controller.hasRooms ? () => _openAssignRoomDialog(student) : null,
              icon: const Icon(Icons.meeting_room_outlined),
              label: const Text('Room'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateStudentDialog() async {
    final result = await showDialog<StudentFormResult>(
      context: context,
      builder: (context) => const StudentFormDialog(),
    );

    if (result == null) {
      return;
    }

    final success = await _controller.createStudent(
      name: result.name,
      registrationNo: result.registrationNo,
      phone: result.phone,
      isActive: result.isActive,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student created.')),
      );
    }
  }

  Future<void> _openEditStudentDialog(StudentListItem student) async {
    final result = await showDialog<StudentFormResult>(
      context: context,
      builder: (context) => StudentFormDialog(
        initialStudent: StudentRecord(
          id: student.id,
          name: student.name,
          registrationNo: student.registrationNo,
          phone: student.phone,
          isActive: student.isActive,
        ),
      ),
    );

    if (result == null) {
      return;
    }

    final success = await _controller.updateStudent(
      StudentRecord(
        id: student.id,
        name: result.name,
        registrationNo: result.registrationNo,
        phone: result.phone,
        isActive: result.isActive,
      ),
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student updated.')),
      );
    }
  }

  Future<void> _openAssignRoomDialog(StudentListItem student) async {
    if (!_controller.hasRooms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one room first.')),
      );
      return;
    }

    final result = await showDialog<AssignRoomResult>(
      context: context,
      builder: (context) => AssignRoomDialog(rooms: _controller.rooms),
    );

    if (result == null) {
      return;
    }

    final success = await _controller.assignStudentToRoom(
      studentId: student.id,
      roomId: result.roomId,
      startDate: result.startDate,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room assignment saved.')),
      );
    }
  }

  Future<void> _confirmDeleteStudent(StudentListItem student) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete student'),
          content: Text(
            'Delete "${student.name}"? This will also remove linked assignments and attendance records.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    final success = await _controller.deleteStudent(student.id);

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student deleted.')),
      );
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

class _StudentErrorBanner extends StatelessWidget {
  const _StudentErrorBanner({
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

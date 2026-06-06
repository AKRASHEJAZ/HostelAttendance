import 'package:flutter/material.dart';

import '../../../data/models/student_list_item.dart';

class OutPassFormResult {
  const OutPassFormResult({
    required this.studentId,
    required this.reason,
    required this.outTime,
    this.expectedReturnTime,
    this.note,
  });

  final int studentId;
  final String reason;
  final DateTime outTime;
  final DateTime? expectedReturnTime;
  final String? note;
}

class OutPassFormDialog extends StatefulWidget {
  const OutPassFormDialog({
    super.key,
    required this.students,
  });

  final List<StudentListItem> students;

  @override
  State<OutPassFormDialog> createState() => _OutPassFormDialogState();
}

class _OutPassFormDialogState extends State<OutPassFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reasonController;
  late final TextEditingController _noteController;
  int? _selectedStudentId;
  late DateTime _outTime;
  DateTime? _expectedReturnTime;

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController();
    _noteController = TextEditingController();
    _selectedStudentId = widget.students.isEmpty ? null : widget.students.first.id;
    final now = DateTime.now();
    _outTime = DateTime(now.year, now.month, now.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New out pass'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _selectedStudentId,
                decoration: const InputDecoration(labelText: 'Student'),
                items: widget.students
                    .map(
                      (student) => DropdownMenuItem<int>(
                        value: student.id,
                        child: Text('${student.name} • ${student.registrationNo}'),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedStudentId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Select a student.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reasonController,
                decoration: const InputDecoration(labelText: 'Reason'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Reason is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Out time'),
                subtitle: Text(_formatDateTime(_outTime)),
                trailing: const Icon(Icons.schedule_outlined),
                onTap: _pickOutTime,
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Expected return'),
                subtitle: Text(
                  _expectedReturnTime == null
                      ? 'Not set'
                      : _formatDateTime(_expectedReturnTime!),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_expectedReturnTime != null)
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _expectedReturnTime = null;
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                    const Icon(Icons.event_available_outlined),
                  ],
                ),
                onTap: _pickExpectedReturnTime,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }

  Future<void> _pickOutTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _outTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_outTime),
    );
    if (time == null) {
      return;
    }

    setState(() {
      _outTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      if (_expectedReturnTime != null && _expectedReturnTime!.isBefore(_outTime)) {
        _expectedReturnTime = null;
      }
    });
  }

  Future<void> _pickExpectedReturnTime() async {
    final baseDate = _expectedReturnTime ?? _outTime;
    final date = await showDatePicker(
      context: context,
      initialDate: baseDate,
      firstDate: _outTime,
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(baseDate),
    );
    if (time == null) {
      return;
    }

    final pickedDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (pickedDateTime.isBefore(_outTime)) {
      return;
    }

    setState(() {
      _expectedReturnTime = pickedDateTime;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      OutPassFormResult(
        studentId: _selectedStudentId!,
        reason: _reasonController.text.trim(),
        outTime: _outTime,
        expectedReturnTime: _expectedReturnTime,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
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

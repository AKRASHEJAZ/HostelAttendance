import 'package:flutter/material.dart';

import '../../../data/models/student_record.dart';

class StudentFormResult {
  const StudentFormResult({
    required this.name,
    required this.registrationNo,
    this.phone,
    required this.isActive,
  });

  final String name;
  final String registrationNo;
  final String? phone;
  final bool isActive;
}

class StudentFormDialog extends StatefulWidget {
  const StudentFormDialog({
    super.key,
    this.initialStudent,
  });

  final StudentRecord? initialStudent;

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _registrationController;
  late final TextEditingController _phoneController;
  late bool _isActive;

  bool get _isEditing => widget.initialStudent != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialStudent?.name ?? '');
    _registrationController = TextEditingController(
      text: widget.initialStudent?.registrationNo ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.initialStudent?.phone ?? '',
    );
    _isActive = widget.initialStudent?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _registrationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit student' : 'Add student'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Student name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Student name is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _registrationController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Registration number',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Registration number is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  hintText: 'Optional',
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _isActive,
                contentPadding: EdgeInsets.zero,
                title: const Text('Active student'),
                onChanged: (value) {
                  setState(() {
                    _isActive = value;
                  });
                },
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
          child: Text(_isEditing ? 'Save' : 'Create'),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      StudentFormResult(
        name: _nameController.text.trim(),
        registrationNo: _registrationController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        isActive: _isActive,
      ),
    );
  }
}

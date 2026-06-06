import 'package:flutter/material.dart';

import '../../../data/models/hostel_room.dart';

class AssignRoomResult {
  const AssignRoomResult({
    required this.roomId,
    required this.startDate,
  });

  final int roomId;
  final DateTime startDate;
}

class AssignRoomDialog extends StatefulWidget {
  const AssignRoomDialog({
    super.key,
    required this.rooms,
  });

  final List<HostelRoom> rooms;

  @override
  State<AssignRoomDialog> createState() => _AssignRoomDialogState();
}

class _AssignRoomDialogState extends State<AssignRoomDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _selectedRoomId;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedRoomId = widget.rooms.isEmpty ? null : widget.rooms.first.id;
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Assign room'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedRoomId,
              decoration: const InputDecoration(
                labelText: 'Room',
              ),
              items: widget.rooms
                  .map(
                    (room) => DropdownMenuItem<int>(
                      value: room.id,
                      child: Text(room.name),
                    ),
                  )
                  .toList(),
              validator: (value) {
                if (value == null) {
                  return 'Select a room.';
                }
                return null;
              },
              onChanged: (value) {
                setState(() {
                  _selectedRoomId = value;
                });
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start date'),
              subtitle: Text(_formatDate(_selectedDate)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Assign'),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      AssignRoomResult(
        roomId: _selectedRoomId!,
        startDate: _selectedDate,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

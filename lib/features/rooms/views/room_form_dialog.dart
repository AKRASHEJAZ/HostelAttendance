import 'package:flutter/material.dart';

import '../../../data/models/hostel_room.dart';

class RoomFormResult {
  const RoomFormResult({
    required this.name,
    this.floor,
    required this.capacity,
  });

  final String name;
  final int? floor;
  final int capacity;
}

class RoomFormDialog extends StatefulWidget {
  const RoomFormDialog({
    super.key,
    this.initialRoom,
  });

  final HostelRoom? initialRoom;

  @override
  State<RoomFormDialog> createState() => _RoomFormDialogState();
}

class _RoomFormDialogState extends State<RoomFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _floorController;
  late final TextEditingController _capacityController;

  bool get _isEditing => widget.initialRoom != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialRoom?.name ?? '');
    _floorController = TextEditingController(
      text: widget.initialRoom?.floor?.toString() ?? '',
    );
    _capacityController = TextEditingController(
      text: widget.initialRoom?.capacity.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _floorController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit room' : 'Add room'),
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
                  labelText: 'Room name',
                  hintText: 'Room A-101',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Room name is required.';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _floorController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Floor',
                  hintText: 'Optional',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }

                  return int.tryParse(value.trim()) == null
                      ? 'Enter a valid number.'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Capacity is required.';
                  }

                  final parsed = int.tryParse(value.trim());
                  if (parsed == null) {
                    return 'Enter a valid number.';
                  }

                  if (parsed <= 0) {
                    return 'Capacity must be greater than zero.';
                  }

                  return null;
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
      RoomFormResult(
        name: _nameController.text.trim(),
        floor: _parseOptionalInt(_floorController.text),
        capacity: int.parse(_capacityController.text.trim()),
      ),
    );
  }

  int? _parseOptionalInt(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    return int.tryParse(value.trim());
  }
}

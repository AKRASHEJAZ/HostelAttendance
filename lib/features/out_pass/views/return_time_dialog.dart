import 'package:flutter/material.dart';

class ReturnTimeDialog extends StatefulWidget {
  const ReturnTimeDialog({
    super.key,
    required this.outTime,
  });

  final DateTime outTime;

  @override
  State<ReturnTimeDialog> createState() => _ReturnTimeDialogState();
}

class _ReturnTimeDialogState extends State<ReturnTimeDialog> {
  late DateTime _returnedTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _returnedTime = now.isBefore(widget.outTime) ? widget.outTime : now;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mark returned'),
      content: ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Return time'),
        subtitle: Text(_formatDateTime(_returnedTime)),
        trailing: const Icon(Icons.login_outlined),
        onTap: _pickReturnedTime,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_returnedTime),
          child: const Text('Save'),
        ),
      ],
    );
  }

  Future<void> _pickReturnedTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _returnedTime,
      firstDate: widget.outTime,
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) {
      return;
    }

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_returnedTime),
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

    if (pickedDateTime.isBefore(widget.outTime)) {
      return;
    }

    setState(() {
      _returnedTime = pickedDateTime;
    });
  }

  String _formatDateTime(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '${value.year}-$month-$day $hour:$minute';
  }
}

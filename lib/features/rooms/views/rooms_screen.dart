import 'package:flutter/material.dart';

import '../../../data/db/app_database.dart';
import '../../../data/models/hostel_room.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../core/widgets/app_entrance.dart';
import '../../../core/widgets/app_empty_state_card.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_panel.dart';
import '../../../core/widgets/theme_mode_button.dart';
import '../controllers/rooms_controller.dart';
import 'room_form_dialog.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  late final RoomsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RoomsController(
      RoomRepository(AppDatabase.instance),
    );
    _controller.loadRooms();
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
        title: const Text('Rooms'),
        actions: [
          const ThemeModeButton(),
        ],
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _controller.loadRooms,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                const AppEntrance(
                  child: AppPageHeader(
                    title: 'Rooms',
                  ),
                ),
                const SizedBox(height: 20),
                if (_controller.errorMessage != null) ...[
                  const SizedBox(height: 16),
                  AppEntrance(
                    delay: const Duration(milliseconds: 90),
                    child: _RoomErrorBanner(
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
                else if (!_controller.hasRooms)
                  AppEntrance(
                    delay: const Duration(milliseconds: 110),
                    child: const AppEmptyStateCard(
                      icon: Icons.meeting_room_outlined,
                      title: 'No rooms',
                    ),
                  )
                else
                  ..._controller.rooms.asMap().entries.map(
                        (entry) => AppEntrance(
                          delay: Duration(milliseconds: 80 + (entry.key * 25)),
                          child: _buildRoomCard(entry.value),
                        ),
                      ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'rooms_add_fab',
        onPressed: _openCreateRoomDialog,
        label: const Text('Add room'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRoomCard(HostelRoom room) {
    final details = <String>[
      if (room.floor != null) 'Floor ${room.floor}',
      'Capacity ${room.capacity}',
    ];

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
                  child: Text(
                    room.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Room actions',
                  onSelected: (value) {
                    if (value == 'edit') {
                      _openEditRoomDialog(room);
                    } else if (value == 'delete') {
                      _confirmDeleteRoom(room);
                    }
                  },
                  itemBuilder: (context) => const [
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
            if (details.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                details.join(' • '),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:
                          Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openCreateRoomDialog() async {
    final result = await showDialog<RoomFormResult>(
      context: context,
      builder: (context) => const RoomFormDialog(),
    );

    if (result == null) {
      return;
    }

    final success = await _controller.createRoom(
      name: result.name,
      floor: result.floor,
      capacity: result.capacity,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room created.')),
      );
    }
  }

  Future<void> _openEditRoomDialog(HostelRoom room) async {
    final result = await showDialog<RoomFormResult>(
      context: context,
      builder: (context) => RoomFormDialog(initialRoom: room),
    );

    if (result == null) {
      return;
    }

    final success = await _controller.updateRoom(
      room: room,
      name: result.name,
      floor: result.floor,
      capacity: result.capacity,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room updated.')),
      );
    }
  }

  Future<void> _confirmDeleteRoom(HostelRoom room) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete room'),
          content: Text('Delete "${room.name}"? This will also remove linked assignments and attendance records.'),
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

    final success = await _controller.deleteRoom(room.id!);

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room deleted.')),
      );
    }
  }
}

class _RoomErrorBanner extends StatelessWidget {
  const _RoomErrorBanner({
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

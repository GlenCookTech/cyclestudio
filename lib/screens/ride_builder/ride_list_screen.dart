import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/ride.dart';
import '../../providers/ride_provider.dart';

class RideListScreen extends ConsumerWidget {
  const RideListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rides = ref.watch(rideListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Rides'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: rides.isEmpty ? _buildEmptyState(context, ref) : _buildRideList(context, ref, rides, theme),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNewRide(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New Ride'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_bike, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No rides yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first ride to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _createNewRide(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Create Ride'),
          ),
        ],
      ),
    );
  }

  Widget _buildRideList(BuildContext context, WidgetRef ref, List<Ride> rides, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80, top: 8),
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];
        return _RideCard(ride: ride);
      },
    );
  }

  void _createNewRide(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => _NewRideDialog(
        onCreated: (ride) {
          ref.read(rideListProvider.notifier).addRide(ride);
          ref.read(currentRideProvider.notifier).setRide(ride);
          context.push('/ride-editor');
        },
      ),
    );
  }
}

class _RideCard extends ConsumerWidget {
  final Ride ride;

  const _RideCard({required this.ride});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ref.read(currentRideProvider.notifier).setRide(ride);
          context.push('/ride-editor');
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ride.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleMenuAction(context, ref, value),
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                      const PopupMenuItem(value: 'instructor', child: Text('Instructor Mode')),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Segment intensity bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Row(
                  children: ride.segments.map((segment) {
                    final flex = segment.duration.inSeconds;
                    return Expanded(
                      flex: flex,
                      child: Container(
                        height: 8,
                        color: Color(segment.intensity.colorValue),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.timer_outlined,
                    label: ride.totalDurationFormatted,
                  ),
                  const SizedBox(width: 12),
                  _InfoChip(
                    icon: Icons.segment,
                    label: '${ride.segmentCount} segments',
                  ),
                  if (ride.spotifyPlaylistId != null) ...[
                    const SizedBox(width: 12),
                    _InfoChip(
                      icon: Icons.music_note,
                      label: 'Synced',
                      color: Colors.green,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleMenuAction(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'duplicate':
        ref.read(rideListProvider.notifier).duplicateRide(ride.id);
      case 'instructor':
        ref.read(currentRideProvider.notifier).setRide(ride);
        context.push('/instructor');
      case 'delete':
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Ride'),
            content: Text('Delete "${ride.name}"? This cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  ref.read(rideListProvider.notifier).deleteRide(ride.id);
                  Navigator.pop(ctx);
                },
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoChip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color ?? Colors.grey[600]),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color ?? Colors.grey[600],
              ),
        ),
      ],
    );
  }
}

class _NewRideDialog extends StatefulWidget {
  final void Function(Ride ride) onCreated;

  const _NewRideDialog({required this.onCreated});

  @override
  State<_NewRideDialog> createState() => _NewRideDialogState();
}

class _NewRideDialogState extends State<_NewRideDialog> {
  final _nameController = TextEditingController(text: 'New Ride');
  bool _useTemplate = true;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Ride'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Ride Name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Use 50-min template'),
            subtitle: const Text('Pre-fills a standard ride arc'),
            value: _useTemplate,
            onChanged: (v) => setState(() => _useTemplate = v),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            if (name.isEmpty) return;

            final ride = _useTemplate
                ? Ride.defaultTemplate(name: name)
                : Ride(name: name);

            Navigator.pop(context);
            widget.onCreated(ride);
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

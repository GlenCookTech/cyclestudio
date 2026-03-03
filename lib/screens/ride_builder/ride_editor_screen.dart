import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/ride.dart';
import '../../models/segment.dart';
import '../../providers/ride_provider.dart';
import '../../widgets/segment_card.dart';
import 'segment_editor_sheet.dart';

class RideEditorScreen extends ConsumerStatefulWidget {
  const RideEditorScreen({super.key});

  @override
  ConsumerState<RideEditorScreen> createState() => _RideEditorScreenState();
}

class _RideEditorScreenState extends ConsumerState<RideEditorScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final ride = ref.read(currentRideProvider);
    _nameController = TextEditingController(text: ride?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ride = ref.watch(currentRideProvider);
    if (ride == null) {
      return const Scaffold(body: Center(child: Text('No ride selected')));
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Ride'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => _saveAndPop(ride),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow_rounded),
            tooltip: 'Instructor Mode',
            onPressed: () {
              _saveRide(ride);
              context.push('/instructor');
            },
          ),
          IconButton(
            icon: const Icon(Icons.music_note),
            tooltip: 'Export to Spotify',
            onPressed: () => context.push('/spotify-export'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Ride header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _nameController,
              style: theme.textTheme.headlineSmall,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Ride name...',
              ),
              onChanged: (value) {
                ref.read(currentRideProvider.notifier).updateName(value);
              },
            ),
          ),
          // Ride stats bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Chip(
                  avatar: const Icon(Icons.timer, size: 16),
                  label: Text(ride.totalDurationFormatted),
                ),
                const SizedBox(width: 8),
                Chip(
                  avatar: const Icon(Icons.segment, size: 16),
                  label: Text('${ride.segmentCount} segments'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // Intensity arc preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _IntensityArc(segments: ride.segments),
          ),
          const SizedBox(height: 8),
          // Segment list
          Expanded(
            child: ride.segments.isEmpty
                ? _buildEmptySegments()
                : _buildSegmentList(ride),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addSegment(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptySegments() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timeline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Add segments to build your ride',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentList(Ride ride) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: ride.segments.length,
      onReorder: (oldIndex, newIndex) {
        ref.read(currentRideProvider.notifier).reorderSegments(oldIndex, newIndex);
      },
      itemBuilder: (context, index) {
        final segment = ride.segments[index];
        return SegmentCard(
          key: ValueKey(segment.id),
          segment: segment,
          index: index,
          onTap: () => _editSegment(context, segment),
          onDelete: () {
            ref.read(currentRideProvider.notifier).removeSegment(segment.id);
          },
        );
      },
    );
  }

  void _addSegment(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SegmentEditorSheet(
        onSave: (segment) {
          ref.read(currentRideProvider.notifier).addSegment(segment);
        },
      ),
    );
  }

  void _editSegment(BuildContext context, Segment segment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => SegmentEditorSheet(
        segment: segment,
        onSave: (updated) {
          ref.read(currentRideProvider.notifier).updateSegment(updated);
        },
      ),
    );
  }

  void _saveRide(Ride ride) {
    ref.read(rideListProvider.notifier).updateRide(ride);
  }

  void _saveAndPop(Ride ride) {
    _saveRide(ride);
    context.pop();
  }
}

class _IntensityArc extends StatelessWidget {
  final List<Segment> segments;

  const _IntensityArc({required this.segments});

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const SizedBox(height: 40);
    }

    return SizedBox(
      height: 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: segments.map((s) {
          final heightFraction = s.intensity.level / Intensity.allOut.level;
          return Expanded(
            flex: s.duration.inSeconds,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: FractionallySizedBox(
                heightFactor: 0.2 + (heightFraction * 0.8),
                alignment: Alignment.bottomCenter,
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(s.intensity.colorValue),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

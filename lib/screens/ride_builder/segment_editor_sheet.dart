import 'package:flutter/material.dart';
import '../../models/segment.dart';
import '../../models/spotify_track.dart';
import '../ride_builder/track_search_sheet.dart';

class SegmentEditorSheet extends StatefulWidget {
  final Segment? segment;
  final void Function(Segment segment) onSave;

  const SegmentEditorSheet({
    super.key,
    this.segment,
    required this.onSave,
  });

  @override
  State<SegmentEditorSheet> createState() => _SegmentEditorSheetState();
}

class _SegmentEditorSheetState extends State<SegmentEditorSheet> {
  late SegmentType _type;
  late int _durationMinutes;
  late int _durationSeconds;
  late Intensity _intensity;
  late TextEditingController _notesController;
  SpotifyTrack? _track;

  bool get isEditing => widget.segment != null;

  @override
  void initState() {
    super.initState();
    final s = widget.segment;
    _type = s?.type ?? SegmentType.intervals;
    _durationMinutes = s?.duration.inMinutes ?? 5;
    _durationSeconds = (s?.duration.inSeconds ?? 300) % 60;
    _intensity = s?.intensity ?? Intensity.moderate;
    _notesController = TextEditingController(text: s?.notes ?? '');
    _track = s?.track;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: ListView(
            controller: scrollController,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isEditing ? 'Edit Segment' : 'Add Segment',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),

              // Segment Type
              Text('Segment Type', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SegmentType.values.map((type) {
                  final selected = _type == type;
                  return ChoiceChip(
                    label: Text(type.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _type = type),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Duration
              Text('Duration', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DurationField(
                      label: 'Minutes',
                      value: _durationMinutes,
                      max: 30,
                      onChanged: (v) => setState(() => _durationMinutes = v),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _DurationField(
                      label: 'Seconds',
                      value: _durationSeconds,
                      max: 59,
                      onChanged: (v) => setState(() => _durationSeconds = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Intensity
              Text('Intensity', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              _IntensitySelector(
                value: _intensity,
                onChanged: (v) => setState(() => _intensity = v),
              ),
              const SizedBox(height: 24),

              // Notes
              Text('Cue Notes', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'e.g. "Add resistance in 10 seconds"',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Track
              Text('Track', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              _track != null ? _buildTrackTile() : _buildAddTrackButton(),
              const SizedBox(height: 32),

              // Save button
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(isEditing ? 'Update Segment' : 'Add Segment'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrackTile() {
    return Card(
      child: ListTile(
        leading: _track!.albumArt.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.network(
                  _track!.albumArt,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              )
            : const Icon(Icons.music_note),
        title: Text(_track!.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(_track!.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => setState(() => _track = null),
        ),
      ),
    );
  }

  Widget _buildAddTrackButton() {
    return OutlinedButton.icon(
      onPressed: _searchTrack,
      icon: const Icon(Icons.search),
      label: const Text('Search Spotify'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
      ),
    );
  }

  void _searchTrack() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => TrackSearchSheet(
        onTrackSelected: (track) {
          setState(() => _track = track);
        },
      ),
    );
  }

  void _save() {
    final duration = Duration(
      minutes: _durationMinutes,
      seconds: _durationSeconds,
    );

    if (duration.inSeconds == 0) return;

    final segment = widget.segment != null
        ? widget.segment!.copyWith(
            type: _type,
            duration: duration,
            intensity: _intensity,
            notes: _notesController.text.trim(),
            track: _track,
            clearTrack: _track == null,
          )
        : Segment(
            type: _type,
            duration: duration,
            intensity: _intensity,
            notes: _notesController.text.trim(),
            track: _track,
          );

    widget.onSave(segment);
    Navigator.pop(context);
  }
}

class _DurationField extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _DurationField({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Row(
          children: [
            IconButton.outlined(
              onPressed: value > 0 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove, size: 18),
              iconSize: 18,
            ),
            Expanded(
              child: Center(
                child: Text(
                  '$value',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            IconButton.outlined(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add, size: 18),
              iconSize: 18,
            ),
          ],
        ),
      ],
    );
  }
}

class _IntensitySelector extends StatelessWidget {
  final Intensity value;
  final ValueChanged<Intensity> onChanged;

  const _IntensitySelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: Intensity.values.map((intensity) {
        final selected = value == intensity;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(intensity),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? Color(intensity.colorValue)
                    : Color(intensity.colorValue).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: selected
                    ? Border.all(color: Color(intensity.colorValue), width: 2)
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    '${intensity.level}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Color(intensity.colorValue),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    intensity.label,
                    style: TextStyle(
                      fontSize: 10,
                      color: selected ? Colors.white : Color(intensity.colorValue),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

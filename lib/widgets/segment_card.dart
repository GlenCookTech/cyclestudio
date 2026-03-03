import 'package:flutter/material.dart';
import '../models/segment.dart';

class SegmentCard extends StatelessWidget {
  final Segment segment;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SegmentCard({
    super.key,
    required this.segment,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  String get _durationFormatted {
    final minutes = segment.duration.inMinutes;
    final seconds = segment.duration.inSeconds % 60;
    if (seconds == 0) return '${minutes}m';
    return '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final intensityColor = Color(segment.intensity.colorValue);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Intensity bar
              Container(
                width: 6,
                height: 56,
                decoration: BoxDecoration(
                  color: intensityColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 12),
              // Segment info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          segment.type.label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: intensityColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            segment.intensity.label,
                            style: TextStyle(
                              fontSize: 11,
                              color: intensityColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _durationFormatted,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    if (segment.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        segment.notes,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (segment.track != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.music_note, size: 14, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${segment.track!.name} — ${segment.track!.artist}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey[400],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              // Delete + drag handle
              IconButton(
                icon: Icon(Icons.delete_outline, size: 20, color: Colors.grey[400]),
                onPressed: onDelete,
              ),
              ReorderableDragStartListener(
                index: index,
                child: Icon(Icons.drag_handle, color: Colors.grey[400]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

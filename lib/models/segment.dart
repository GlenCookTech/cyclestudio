import 'package:uuid/uuid.dart';
import 'spotify_track.dart';

enum SegmentType {
  warmup('Warm-up'),
  climb('Climb'),
  intervals('Intervals'),
  sprints('Sprints'),
  peak('Peak'),
  cooldown('Cooldown'),
  recovery('Recovery'),
  freeride('Freeride');

  final String label;
  const SegmentType(this.label);
}

enum Intensity {
  easy(1, 'Easy', 0xFF4CAF50),
  moderate(2, 'Moderate', 0xFF8BC34A),
  steady(3, 'Steady', 0xFFFFEB3B),
  hard(4, 'Hard', 0xFFFF9800),
  allOut(5, 'All Out', 0xFFF44336);

  final int level;
  final String label;
  final int colorValue;
  const Intensity(this.level, this.label, this.colorValue);
}

class Segment {
  final String id;
  final SegmentType type;
  final Duration duration;
  final Intensity intensity;
  final String notes;
  final SpotifyTrack? track;

  Segment({
    String? id,
    required this.type,
    required this.duration,
    required this.intensity,
    this.notes = '',
    this.track,
  }) : id = id ?? const Uuid().v4();

  Segment copyWith({
    SegmentType? type,
    Duration? duration,
    Intensity? intensity,
    String? notes,
    SpotifyTrack? track,
    bool clearTrack = false,
  }) {
    return Segment(
      id: id,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      intensity: intensity ?? this.intensity,
      notes: notes ?? this.notes,
      track: clearTrack ? null : (track ?? this.track),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'duration_seconds': duration.inSeconds,
        'intensity': intensity.name,
        'notes': notes,
        'track': track?.toJson(),
      };

  factory Segment.fromJson(Map<String, dynamic> json) => Segment(
        id: json['id'] as String,
        type: SegmentType.values.byName(json['type'] as String),
        duration: Duration(seconds: json['duration_seconds'] as int),
        intensity: Intensity.values.byName(json['intensity'] as String),
        notes: json['notes'] as String? ?? '',
        track: json['track'] != null
            ? SpotifyTrack.fromJson(json['track'] as Map<String, dynamic>)
            : null,
      );
}

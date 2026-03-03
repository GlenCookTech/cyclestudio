import 'package:uuid/uuid.dart';
import 'segment.dart';

class Ride {
  final String id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Segment> segments;
  final String? spotifyPlaylistId;

  Ride({
    String? id,
    required this.name,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Segment>? segments,
    this.spotifyPlaylistId,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        segments = segments ?? [];

  Duration get totalDuration =>
      segments.fold(Duration.zero, (sum, s) => sum + s.duration);

  String get totalDurationFormatted {
    final minutes = totalDuration.inMinutes;
    final seconds = totalDuration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  int get segmentCount => segments.length;

  Ride copyWith({
    String? name,
    List<Segment>? segments,
    String? spotifyPlaylistId,
    bool clearPlaylistId = false,
  }) {
    return Ride(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      segments: segments ?? this.segments,
      spotifyPlaylistId:
          clearPlaylistId ? null : (spotifyPlaylistId ?? this.spotifyPlaylistId),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
        'segments': segments.map((s) => s.toJson()).toList(),
        'spotify_playlist_id': spotifyPlaylistId,
      };

  factory Ride.fromJson(Map<String, dynamic> json) => Ride(
        id: json['id'] as String,
        name: json['name'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        segments: (json['segments'] as List)
            .map((s) => Segment.fromJson(s as Map<String, dynamic>))
            .toList(),
        spotifyPlaylistId: json['spotify_playlist_id'] as String?,
      );

  /// Creates a default 50-minute ride arc template
  factory Ride.defaultTemplate({String name = 'New Ride'}) {
    return Ride(
      name: name,
      segments: [
        Segment(
          type: SegmentType.warmup,
          duration: const Duration(minutes: 5),
          intensity: Intensity.easy,
          notes: 'Easy spin, find your rhythm',
        ),
        Segment(
          type: SegmentType.climb,
          duration: const Duration(minutes: 8),
          intensity: Intensity.moderate,
          notes: 'Seated climb, steady resistance',
        ),
        Segment(
          type: SegmentType.intervals,
          duration: const Duration(minutes: 10),
          intensity: Intensity.hard,
          notes: '30 on / 30 off intervals',
        ),
        Segment(
          type: SegmentType.sprints,
          duration: const Duration(minutes: 8),
          intensity: Intensity.allOut,
          notes: '15-second sprint bursts',
        ),
        Segment(
          type: SegmentType.peak,
          duration: const Duration(minutes: 7),
          intensity: Intensity.allOut,
          notes: 'Final push — leave it all on the bike',
        ),
        Segment(
          type: SegmentType.recovery,
          duration: const Duration(minutes: 4),
          intensity: Intensity.moderate,
          notes: 'Active recovery, lower resistance',
        ),
        Segment(
          type: SegmentType.cooldown,
          duration: const Duration(minutes: 8),
          intensity: Intensity.easy,
          notes: 'Easy spin, stretch it out',
        ),
      ],
    );
  }
}

class SpotifyTrack {
  final String id;
  final String name;
  final String artist;
  final String albumArt;
  final String uri;
  final int durationMs;

  const SpotifyTrack({
    required this.id,
    required this.name,
    required this.artist,
    required this.albumArt,
    required this.uri,
    required this.durationMs,
  });

  String get durationFormatted {
    final minutes = (durationMs / 60000).floor();
    final seconds = ((durationMs % 60000) / 1000).floor();
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'artist': artist,
        'album_art': albumArt,
        'uri': uri,
        'duration_ms': durationMs,
      };

  factory SpotifyTrack.fromJson(Map<String, dynamic> json) => SpotifyTrack(
        id: json['id'] as String,
        name: json['name'] as String,
        artist: json['artist'] as String,
        albumArt: json['album_art'] as String? ?? '',
        uri: json['uri'] as String,
        durationMs: json['duration_ms'] as int,
      );
}

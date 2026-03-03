import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/ride_provider.dart';
import '../../services/spotify_service.dart';

class SpotifyExportScreen extends ConsumerStatefulWidget {
  const SpotifyExportScreen({super.key});

  @override
  ConsumerState<SpotifyExportScreen> createState() =>
      _SpotifyExportScreenState();
}

class _SpotifyExportScreenState extends ConsumerState<SpotifyExportScreen> {
  bool _exporting = false;
  String? _error;
  String? _playlistId;

  @override
  Widget build(BuildContext context) {
    final ride = ref.watch(currentRideProvider);
    final spotify = ref.watch(spotifyServiceProvider);
    final theme = Theme.of(context);

    if (ride == null) {
      return const Scaffold(body: Center(child: Text('No ride selected')));
    }

    final tracksWithMusic = ride.segments.where((s) => s.track != null).toList();
    final trackUris = tracksWithMusic.map((s) => s.track!.uri).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Export to Spotify')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              ride.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${tracksWithMusic.length} of ${ride.segments.length} segments have tracks',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),

            // Track list preview
            Expanded(
              child: Card(
                child: tracksWithMusic.isEmpty
                    ? const Center(
                        child: Text('No tracks attached to segments yet'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(8),
                        itemCount: tracksWithMusic.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final segment = tracksWithMusic[index];
                          final track = segment.track!;
                          return ListTile(
                            leading: Text(
                              '${index + 1}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.grey[500],
                              ),
                            ),
                            title: Text(
                              track.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${segment.type.label} — ${track.artist}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Color(segment.intensity.colorValue),
                                shape: BoxShape.circle,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 16),

            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
            ],

            if (_playlistId != null) ...[
              FilledButton.icon(
                onPressed: () => spotify.openPlaylist(_playlistId!),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Open Playlist in Spotify'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: const Color(0xFF1DB954),
                ),
              ),
            ] else ...[
              if (!spotify.isAuthenticated) ...[
                FilledButton.icon(
                  onPressed: () => spotify.launchAuth(),
                  icon: const Icon(Icons.link),
                  label: const Text('Connect Spotify First'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ] else ...[
                FilledButton.icon(
                  onPressed: _exporting || trackUris.isEmpty ? null : () => _export(spotify, ride.name, trackUris),
                  icon: _exporting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.upload),
                  label: Text(
                    ride.spotifyPlaylistId != null
                        ? 'Update Spotify Playlist'
                        : 'Export Ride to Spotify',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: const Color(0xFF1DB954),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _export(
    SpotifyService spotify,
    String rideName,
    List<String> trackUris,
  ) async {
    setState(() {
      _exporting = true;
      _error = null;
    });

    try {
      final ride = ref.read(currentRideProvider)!;

      if (ride.spotifyPlaylistId != null) {
        // Update existing playlist
        final success = await spotify.updatePlaylist(
          playlistId: ride.spotifyPlaylistId!,
          trackUris: trackUris,
        );
        if (success) {
          setState(() => _playlistId = ride.spotifyPlaylistId);
        } else {
          setState(() => _error = 'Failed to update playlist');
        }
      } else {
        // Create new playlist
        final userId = await spotify.getCurrentUserId();
        if (userId == null) {
          setState(() => _error = 'Could not get Spotify user');
          return;
        }

        final playlistId = await spotify.createPlaylist(
          userId: userId,
          name: 'Ride: $rideName',
          trackUris: trackUris,
        );

        if (playlistId != null) {
          ref.read(currentRideProvider.notifier).setPlaylistId(playlistId);
          ref.read(rideListProvider.notifier).updateRide(
                ref.read(currentRideProvider)!,
              );
          setState(() => _playlistId = playlistId);
        } else {
          setState(() => _error = 'Failed to create playlist');
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }
}

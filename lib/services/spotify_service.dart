import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/spotify_track.dart';

class SpotifyConfig {
  // Replace these with your Spotify app credentials
  static const clientId = 'YOUR_SPOTIFY_CLIENT_ID';
  static const redirectUri = 'ridebuilder://callback';
  static const scopes = 'playlist-modify-public playlist-modify-private';

  static Uri get authUri => Uri.https('accounts.spotify.com', '/authorize', {
        'client_id': clientId,
        'response_type': 'token',
        'redirect_uri': redirectUri,
        'scope': scopes,
      });
}

class SpotifyService {
  String? _accessToken;

  String? get accessToken => _accessToken;
  bool get isAuthenticated => _accessToken != null;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('spotify_token');
  }

  Future<void> saveToken(String token) async {
    _accessToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('spotify_token', token);
  }

  Future<void> clearToken() async {
    _accessToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('spotify_token');
  }

  Future<void> launchAuth() async {
    final uri = SpotifyConfig.authUri;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Handle the OAuth callback URI and extract the token
  bool handleCallback(Uri uri) {
    final fragment = uri.fragment;
    if (fragment.isEmpty) return false;

    final params = Uri.splitQueryString(fragment);
    final token = params['access_token'];
    if (token != null) {
      saveToken(token);
      return true;
    }
    return false;
  }

  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_accessToken',
        'Content-Type': 'application/json',
      };

  Future<List<SpotifyTrack>> searchTracks(String query) async {
    if (!isAuthenticated) return [];

    final uri = Uri.https('api.spotify.com', '/v1/search', {
      'q': query,
      'type': 'track',
      'limit': '20',
    });

    final response = await http.get(uri, headers: _headers);
    if (response.statusCode != 200) return [];

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final tracks = data['tracks']['items'] as List;

    return tracks.map((t) {
      final artists =
          (t['artists'] as List).map((a) => a['name'] as String).join(', ');
      final images = t['album']['images'] as List;
      final albumArt = images.isNotEmpty ? images[0]['url'] as String : '';

      return SpotifyTrack(
        id: t['id'] as String,
        name: t['name'] as String,
        artist: artists,
        albumArt: albumArt,
        uri: t['uri'] as String,
        durationMs: t['duration_ms'] as int,
      );
    }).toList();
  }

  /// Create a new playlist and add tracks to it
  Future<String?> createPlaylist({
    required String userId,
    required String name,
    required List<String> trackUris,
  }) async {
    if (!isAuthenticated) return null;

    // Create playlist
    final createUri =
        Uri.https('api.spotify.com', '/v1/users/$userId/playlists');
    final createResponse = await http.post(
      createUri,
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'description': 'Created with Ride Builder',
        'public': false,
      }),
    );

    if (createResponse.statusCode != 201) return null;

    final playlist = jsonDecode(createResponse.body) as Map<String, dynamic>;
    final playlistId = playlist['id'] as String;

    // Add tracks
    if (trackUris.isNotEmpty) {
      final addUri =
          Uri.https('api.spotify.com', '/v1/playlists/$playlistId/tracks');
      await http.post(
        addUri,
        headers: _headers,
        body: jsonEncode({'uris': trackUris}),
      );
    }

    return playlistId;
  }

  /// Update an existing playlist's tracks
  Future<bool> updatePlaylist({
    required String playlistId,
    required List<String> trackUris,
  }) async {
    if (!isAuthenticated) return false;

    final uri =
        Uri.https('api.spotify.com', '/v1/playlists/$playlistId/tracks');
    final response = await http.put(
      uri,
      headers: _headers,
      body: jsonEncode({'uris': trackUris}),
    );

    return response.statusCode == 201;
  }

  /// Get the current Spotify user's ID
  Future<String?> getCurrentUserId() async {
    if (!isAuthenticated) return null;

    final uri = Uri.https('api.spotify.com', '/v1/me');
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode != 200) return null;

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['id'] as String;
  }

  /// Open a playlist in Spotify
  Future<void> openPlaylist(String playlistId) async {
    final uri = Uri.parse('https://open.spotify.com/playlist/$playlistId');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

final spotifyServiceProvider = Provider<SpotifyService>((ref) {
  final service = SpotifyService();
  service.loadToken();
  return service;
});

final spotifyAuthProvider = StateProvider<bool>((ref) {
  return ref.watch(spotifyServiceProvider).isAuthenticated;
});

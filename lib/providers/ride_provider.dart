import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/ride.dart';
import '../models/segment.dart';

class RideListNotifier extends StateNotifier<List<Ride>> {
  RideListNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final ridesJson = prefs.getStringList('rides') ?? [];
    state = ridesJson
        .map((json) => Ride.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final ridesJson = state.map((r) => jsonEncode(r.toJson())).toList();
    await prefs.setStringList('rides', ridesJson);
  }

  void addRide(Ride ride) {
    state = [...state, ride];
    _save();
  }

  void updateRide(Ride ride) {
    state = [
      for (final r in state)
        if (r.id == ride.id) ride else r,
    ];
    _save();
  }

  void deleteRide(String rideId) {
    state = state.where((r) => r.id != rideId).toList();
    _save();
  }

  void duplicateRide(String rideId) {
    final original = state.firstWhere((r) => r.id == rideId);
    final copy = Ride(
      name: '${original.name} (copy)',
      segments: original.segments
          .map((s) => Segment(
                type: s.type,
                duration: s.duration,
                intensity: s.intensity,
                notes: s.notes,
                track: s.track,
              ))
          .toList(),
    );
    addRide(copy);
  }
}

final rideListProvider =
    StateNotifierProvider<RideListNotifier, List<Ride>>((ref) {
  return RideListNotifier();
});

// Provider for the currently-edited ride
class CurrentRideNotifier extends StateNotifier<Ride?> {
  CurrentRideNotifier() : super(null);

  void setRide(Ride ride) => state = ride;
  void clear() => state = null;

  void updateName(String name) {
    if (state != null) state = state!.copyWith(name: name);
  }

  void addSegment(Segment segment) {
    if (state != null) {
      state = state!.copyWith(segments: [...state!.segments, segment]);
    }
  }

  void updateSegment(Segment segment) {
    if (state == null) return;
    state = state!.copyWith(
      segments: [
        for (final s in state!.segments)
          if (s.id == segment.id) segment else s,
      ],
    );
  }

  void removeSegment(String segmentId) {
    if (state == null) return;
    state = state!.copyWith(
      segments: state!.segments.where((s) => s.id != segmentId).toList(),
    );
  }

  void reorderSegments(int oldIndex, int newIndex) {
    if (state == null) return;
    final segments = List<Segment>.from(state!.segments);
    if (newIndex > oldIndex) newIndex--;
    final item = segments.removeAt(oldIndex);
    segments.insert(newIndex, item);
    state = state!.copyWith(segments: segments);
  }

  void setPlaylistId(String playlistId) {
    if (state != null) {
      state = state!.copyWith(spotifyPlaylistId: playlistId);
    }
  }
}

final currentRideProvider =
    StateNotifierProvider<CurrentRideNotifier, Ride?>((ref) {
  return CurrentRideNotifier();
});

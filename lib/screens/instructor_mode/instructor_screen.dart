import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/ride.dart';
import '../../models/segment.dart';
import '../../providers/ride_provider.dart';

class InstructorScreen extends ConsumerStatefulWidget {
  const InstructorScreen({super.key});

  @override
  ConsumerState<InstructorScreen> createState() => _InstructorScreenState();
}

class _InstructorScreenState extends ConsumerState<InstructorScreen> {
  int _currentSegmentIndex = 0;
  int _elapsedSeconds = 0;
  bool _running = false;
  Timer? _timer;

  Ride? get ride => ref.read(currentRideProvider);

  Segment? get currentSegment {
    if (ride == null || _currentSegmentIndex >= ride!.segments.length) {
      return null;
    }
    return ride!.segments[_currentSegmentIndex];
  }

  Segment? get nextSegment {
    if (ride == null || _currentSegmentIndex + 1 >= ride!.segments.length) {
      return null;
    }
    return ride!.segments[_currentSegmentIndex + 1];
  }

  int get remainingSeconds {
    if (currentSegment == null) return 0;
    return currentSegment!.duration.inSeconds - _elapsedSeconds;
  }

  double get segmentProgress {
    if (currentSegment == null) return 0;
    return _elapsedSeconds / currentSegment!.duration.inSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    SystemChrome.setPreferredOrientations([]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Landscape + full screen for instructor mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
  }

  void _tick() {
    if (currentSegment == null) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() {
      _elapsedSeconds++;
      if (_elapsedSeconds >= currentSegment!.duration.inSeconds) {
        // Segment complete — vibrate/sound cue
        HapticFeedback.heavyImpact();
        _advanceSegment();
      }
    });
  }

  void _advanceSegment() {
    if (ride == null) return;
    if (_currentSegmentIndex + 1 >= ride!.segments.length) {
      _timer?.cancel();
      setState(() => _running = false);
      _showRideComplete();
      return;
    }
    setState(() {
      _currentSegmentIndex++;
      _elapsedSeconds = 0;
    });
  }

  void _previousSegment() {
    if (_currentSegmentIndex > 0) {
      setState(() {
        _currentSegmentIndex--;
        _elapsedSeconds = 0;
      });
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _currentSegmentIndex = 0;
      _elapsedSeconds = 0;
      _running = false;
    });
  }

  void _showRideComplete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ride Complete!'),
        content: const Text('Great session.'),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final rideData = ref.watch(currentRideProvider);
    if (rideData == null || rideData.segments.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Instructor Mode')),
        body: const Center(child: Text('No ride loaded')),
      );
    }

    final segment = currentSegment!;
    final theme = Theme.of(context);
    final intensityColor = Color(segment.intensity.colorValue);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: _toggleTimer,
          child: Column(
            children: [
              // Top bar: ride name + exit
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () {
                        _timer?.cancel();
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: Text(
                        rideData.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.restart_alt, color: Colors.white70),
                      onPressed: _reset,
                    ),
                  ],
                ),
              ),

              // Segment progress bar (all segments)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(rideData.segments.length, (i) {
                    final seg = rideData.segments[i];
                    final isActive = i == _currentSegmentIndex;
                    final isDone = i < _currentSegmentIndex;
                    return Expanded(
                      flex: seg.duration.inSeconds,
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: BoxDecoration(
                          color: isDone
                              ? Color(seg.intensity.colorValue)
                              : isActive
                                  ? Color(seg.intensity.colorValue)
                                      .withOpacity(0.7)
                                  : Colors.white12,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const Spacer(),

              // Segment type label
              Text(
                segment.type.label.toUpperCase(),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: intensityColor,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 8),

              // Big countdown
              Text(
                _formatTime(remainingSeconds),
                style: TextStyle(
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),

              // Progress ring
              SizedBox(
                width: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: segmentProgress,
                    backgroundColor: Colors.white12,
                    color: intensityColor,
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Intensity indicator
              _IntensityBar(intensity: segment.intensity),
              const SizedBox(height: 24),

              // Cue notes
              if (segment.notes.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    segment.notes,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              const Spacer(),

              // Next segment preview
              if (nextSegment != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'NEXT: ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white38,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        nextSegment!.type.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Color(nextSegment!.intensity.colorValue),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '  ${_formatTime(nextSegment!.duration.inSeconds)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white54,
                        ),
                      ),
                      if (nextSegment!.track != null) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.music_note, size: 14, color: Colors.white38),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            nextSegment!.track!.name,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white38,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // Controls
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _previousSegment,
                      icon: const Icon(Icons.skip_previous, size: 32),
                      color: Colors.white54,
                    ),
                    const SizedBox(width: 16),
                    FloatingActionButton.large(
                      onPressed: _toggleTimer,
                      backgroundColor: intensityColor,
                      child: Icon(
                        _running ? Icons.pause : Icons.play_arrow,
                        size: 40,
                      ),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      onPressed: _advanceSegment,
                      icon: const Icon(Icons.skip_next, size: 32),
                      color: Colors.white54,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntensityBar extends StatelessWidget {
  final Intensity intensity;

  const _IntensityBar({required this.intensity});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: Intensity.values.map((level) {
        final active = level.level <= intensity.level;
        return Container(
          width: 40,
          height: 16,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: active
                ? Color(level.colorValue)
                : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }).toList(),
    );
  }
}

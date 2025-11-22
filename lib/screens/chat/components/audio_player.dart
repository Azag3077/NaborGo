import 'dart:async';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class _State {
  _State({
    this.isPlaying = false,
    this.isLoading = true,
    this.error,
  });

  final bool isPlaying;
  final bool isLoading;
  final String? error;

  _State copyWith({
    bool? isPlaying,
    bool? isLoading,
    String? error,
  }) =>
      _State(
        isPlaying: isPlaying ?? this.isPlaying,
        isLoading: isLoading ?? this.isLoading,
        error: error ?? this.error,
      );
}

class AudioPlayerNotifier extends StateNotifier<_State> {
  AudioPlayerNotifier(this._path) : super(_State()) {
    _initState();
  }

  final String _path;
  final controller = PlayerController();
  String? _localPath;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  final playerWaveStyle = const PlayerWaveStyle(
    fixedWaveColor: Colors.white54,
    liveWaveColor: Colors.white,
    spacing: 6,
  );

  void _initState() {
    _preparePlayer();
  }

  bool _isRemoteUrl(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Future<String?> _downloadAudioFile(String url) async {
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final directory = await getTemporaryDirectory();
        final fileName = url.split('/').last;
        final file = File('${directory.path}/$fileName');
        await file.writeAsBytes(response.bodyBytes);
        return file.path;
      }
    } catch (e) {
      debugPrint('Error downloading audio: $e');
    }
    return null;
  }

  void _preparePlayer() async {
    try {
      debugPrint('🎵 AudioPlayer: Starting to prepare player for path: $_path');
      state = state.copyWith(isLoading: true, error: null);

      // If it's a remote URL, download it first
      if (_isRemoteUrl(_path)) {
        debugPrint('🎵 AudioPlayer: Detected remote URL, downloading...');
        _localPath = await _downloadAudioFile(_path);
        if (_localPath == null) {
          debugPrint('🎵 AudioPlayer: Failed to download audio file');
          state = state.copyWith(
            isLoading: false,
            error: 'Failed to download audio file',
          );
          return;
        }
        debugPrint('🎵 AudioPlayer: Successfully downloaded to: $_localPath');
      } else {
        debugPrint('🎵 AudioPlayer: Using local path: $_path');
        _localPath = _path;
      }

      debugPrint('🎵 AudioPlayer: Preparing player with path: $_localPath');
      await controller.preparePlayer(
        path: _localPath!,
        shouldExtractWaveform: true,
      );

      if (mounted) {
        _controllerListener(); // Set up listener before marking as ready
        state = state.copyWith(isLoading: false);
        debugPrint('🎵 AudioPlayer: Player prepared successfully');
      }
    } catch (e) {
      debugPrint('🎵 AudioPlayer: Error preparing player: $e');
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          error: 'Unable to load audio: $e',
        );
      }
    }
  }

  void _controllerListener() {
    if (!mounted) return;
    
    _playerStateSubscription?.cancel();
    _playerStateSubscription = controller.onPlayerStateChanged.listen((playState) {
      if (mounted) {
        debugPrint('🎵 AudioPlayer: State changed to: $playState');
        state = state.copyWith(
          isPlaying: playState.isPlaying,
        );
        
        // If playback stopped (not paused), prepare for replay
        if (playState.isStopped && !state.isLoading) {
          debugPrint('🎵 AudioPlayer: Playback stopped, preparing for replay');
          _prepareForReplay();
        }
      }
    });
  }

  void _prepareForReplay() async {
    // No automatic action needed - will re-prepare when user clicks play
    // Just log that playback has stopped
    debugPrint('🎵 AudioPlayer: Playback stopped, will re-initialize on next play');
  }

  @override
  void dispose() {
    try {
      _playerStateSubscription?.cancel();
      controller.removeListener(_controllerListener);
      controller.dispose();
    } catch (e) {
      debugPrint('🎵 AudioPlayer: Error disposing controller: $e');
    }
    
    // Clean up downloaded file if it was remote
    if (_localPath != null && _isRemoteUrl(_path)) {
      try {
        File(_localPath!).deleteSync();
      } catch (e) {
        debugPrint('🎵 AudioPlayer: Error deleting temp audio file: $e');
      }
    }
    super.dispose();
  }

  Future<void> onPlayPause(BuildContext context) async {
    if (!mounted || state.error != null || state.isLoading) return;
    
    try {
      debugPrint('🎵 AudioPlayer: onPlayPause - current state: ${controller.playerState}');
      
      if (controller.playerState.isPlaying) {
        debugPrint('🎵 AudioPlayer: Pausing playback');
        await controller.pausePlayer();
      } else if (controller.playerState.isPaused) {
        debugPrint('🎵 AudioPlayer: Resuming playback');
        await controller.startPlayer();
      } else if (controller.playerState.isStopped) {
        // If stopped, need to stop, re-prepare and play
        debugPrint('🎵 AudioPlayer: Was stopped, re-initializing player');
        if (_localPath != null) {
          await controller.stopPlayer();
          await controller.preparePlayer(
            path: _localPath!,
            shouldExtractWaveform: false, // Skip waveform extraction on replay for speed
          );
          await controller.startPlayer();
          debugPrint('🎵 AudioPlayer: Re-initialized and playing');
        }
      } else {
        debugPrint('🎵 AudioPlayer: Starting playback');
        await controller.startPlayer();
      }
    } catch (e) {
      debugPrint('🎵 AudioPlayer: Error in play/pause: $e');
      // Try to recover by re-preparing
      if (_localPath != null && mounted) {
        try {
          await controller.stopPlayer();
          await controller.preparePlayer(
            path: _localPath!,
            shouldExtractWaveform: false,
          );
          _controllerListener();
          await controller.startPlayer();
        } catch (e2) {
          debugPrint('🎵 AudioPlayer: Error recovering: $e2');
        }
      }
    }
  }
}

final audioPlayerNotifierProvider =
    StateNotifierProvider.family<AudioPlayerNotifier, _State, String>(
        (ref, path) => AudioPlayerNotifier(path));

class AudioPlayer extends ConsumerWidget {
  const AudioPlayer(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioPlayerNotifierProvider(path));
    final notifier = ref.read(audioPlayerNotifierProvider(path).notifier);

    if (state.isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        child: Row(
          children: [
            SizedBox(
              width: 20.sp,
              height: 20.sp,
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Loading audio...',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12.spMin,
              ),
            ),
          ],
        ),
      );
    }

    if (state.error != null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white70,
              size: 20.sp,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Unable to load audio',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12.spMin,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                child: IconButton(
                  onPressed: () => notifier.onPlayPause(context),
                  icon: Icon(
                    state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 24.sp,
                  ),
                  color: Colors.white,
                  padding: EdgeInsets.all(8.sp),
                  constraints: const BoxConstraints(),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: AudioFileWaveforms(
                  size: Size(double.infinity, 50.h),
                  playerController: notifier.controller,
                  waveformType: WaveformType.fitWidth,
                  playerWaveStyle: PlayerWaveStyle(
                    fixedWaveColor: Colors.white.withValues(alpha: 0.3),
                    liveWaveColor: Colors.white,
                    spacing: 4,
                    scaleFactor: 140,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
            ],
          ),
        ],
      ),
    );
  }
}

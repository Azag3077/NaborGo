import 'dart:async';
import 'dart:io';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class _State {
  _State({this.isPlaying = false, this.isLoading = true, this.error});

  final bool isPlaying;
  final bool isLoading;
  final String? error;

  _State copyWith({bool? isPlaying, bool? isLoading, String? error}) =>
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
      state = state.copyWith(isLoading: true, error: null);

      // If it's a remote URL, download it first
      if (_isRemoteUrl(_path)) {
        _localPath = await _downloadAudioFile(_path);
        if (_localPath == null) {
          state = state.copyWith(
            isLoading: false,
            error: 'Failed to download audio file',
          );
          return;
        }
      } else {
        _localPath = _path;
      }

      await controller.preparePlayer(
        path: _localPath!,
        shouldExtractWaveform: true,
      );

      if (mounted) {
        controller.addListener(_controllerListener);
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          isLoading: false,
          error: 'Unable to load audio: $e',
        );
      }
    }
  }

  void _controllerListener() {
    // state = state.copyWith(isPlaying: controller.playerState.isPlaying);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.onPlayerStateChanged.listen((playState) {
        // print(
        //     'AZAG1234 $playState === ${controller.playerState} === ${controller.playerState.isPlaying}');
        state = state.copyWith(isPlaying: playState.isPlaying);
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    controller.removeListener(_controllerListener);
    // Clean up downloaded file if it was remote
    if (_localPath != null && _isRemoteUrl(_path)) {
      try {
        File(_localPath!).deleteSync();
      } catch (e) {
        debugPrint('Error deleting temp audio file: $e');
      }
    }
    super.dispose();
  }

  Future<void> onPlayPause(BuildContext context) async {
    if (state.error != null || state.isLoading) return;
    
    controller.playerState.isPlaying
        ? await controller.pausePlayer()
        : await controller.startPlayer(
            // finishMode: FinishMode.pause,
            // TODO: uncomment and fix.
            );
  }
}

final audioPlayerNotifierProviderAz =
    StateNotifierProvider.family<AudioPlayerNotifier, _State, String>(
        (_, path) => AudioPlayerNotifier(path));

class AudioPlayer extends ConsumerWidget {
  const AudioPlayer(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(audioPlayerNotifierProviderAz(path));
    final notifier = ref.read(audioPlayerNotifierProviderAz(path).notifier);

    if (state.isLoading) {
      return Padding(
        padding: EdgeInsets.all(16.0.sp),
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (state.error != null) {
      return Padding(
        padding: EdgeInsets.all(16.0.sp),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white70,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: () => notifier.onPlayPause(context),
          icon: Icon(
            state.isPlaying ? Icons.pause : Icons.play_arrow,
          ),
          color: Colors.white,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF343145),
            ),
            child: AudioFileWaveforms(
              size: Size.fromHeight(64.0.h),
              playerController: notifier.controller,
              waveformType: WaveformType.long,
              playerWaveStyle: const PlayerWaveStyle(
                fixedWaveColor: Colors.red,
                liveWaveColor: Colors.blue,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

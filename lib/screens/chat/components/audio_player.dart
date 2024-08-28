import 'dart:async';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class _State {
  _State({this.isPlaying = false});

  final bool isPlaying;

  _State copyWith({bool? isPlaying}) =>
      _State(isPlaying: isPlaying ?? this.isPlaying);
}

class AudioPlayerNotifier extends StateNotifier<_State> {
  AudioPlayerNotifier(this._path) : super(_State()) {
    _initState();
  }

  final String _path;
  final controller = PlayerController();

  final playerWaveStyle = const PlayerWaveStyle(
    fixedWaveColor: Colors.white54,
    liveWaveColor: Colors.white,
    spacing: 6,
  );

  void _initState() {
    _preparePlayer();
  }

  void _preparePlayer() async {
    await controller.preparePlayer(
      path: _path,
      shouldExtractWaveform: true,
    );

    if (mounted) {
      controller.addListener(_controllerListener);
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
    super.dispose();
  }

  Future<void> onPlayPause(BuildContext context) async {
    print(controller.playerState);
    controller.playerState.isPlaying
        ? await controller.pausePlayer()
        : await controller.startPlayer(finishMode: FinishMode.pause);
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Text(state.isPlaying.toString()),
        IconButton(
          onPressed: () => notifier.onPlayPause(context),
          icon: Icon(
            state.isPlaying ? Icons.stop : Icons.play_arrow,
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

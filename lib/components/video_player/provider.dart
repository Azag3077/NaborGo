import 'dart:async';
import 'dart:io';

import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/string.dart';
import 'enums.dart';

class _State {
  _State({
    this.isInitialized = false,
    this.isPlaying = false,
    this.showControlLayout = true,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final bool isInitialized;
  final bool isPlaying;
  final bool showControlLayout;
  final Duration position;
  final Duration duration;

  _State copyWith({
    bool? isInitialized,
    bool? isPlaying,
    bool? showControlLayout,
    Duration? position,
    Duration? duration,
  }) {
    return _State(
      isInitialized: isInitialized ?? this.isInitialized,
      isPlaying: isPlaying ?? this.isPlaying,
      showControlLayout: showControlLayout ?? this.showControlLayout,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}

class VideoPlayerNotifier extends StateNotifier<_State> {
  VideoPlayerNotifier(this._ref, this._video) : super(_State()) {
    _initState();
  }

  Timer? _timer;
  late CachedVideoPlayerPlusController controller;
  final StateNotifierProviderRef _ref;
  final String _video;
  final _seekValue = const Duration(seconds: 10);
  final _controlLayoutTimeout = const Duration(seconds: 3);

  Duration _controlLayoutCountdown = Duration.zero;

  void _initState() {
    _initializePlayer();
    _ref.onResume(_onResume);
    _ref.onCancel(_onCancel);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onResume() {
    if (state.isInitialized) {
      controller.play();
    }
  }

  void _onCancel() {
    if (state.isInitialized) {
      controller.pause();
    }
  }

  Future<void> _initializePlayer() async {
    if (_video.isUrl) {
      final uri = Uri.parse(_video);
      controller = CachedVideoPlayerPlusController.networkUrl(uri);
    } else {
      final file = File(_video);
      controller = CachedVideoPlayerPlusController.file(file);
    }

    await controller.initialize();

    if (!mounted) return;

    controller.play();
    controller.addListener(videoPlayerListener);
  }

  void videoPlayerListener() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      state = state.copyWith(
        isInitialized: controller.value.isInitialized,
        isPlaying: controller.value.isPlaying,
        position: controller.value.position,
        duration: controller.value.duration,
      );
    });
  }

  void onTap() {
    state = state.copyWith(showControlLayout: !state.showControlLayout);

    if (state.showControlLayout) {
      if (state.isPlaying) {
        _startTimer(); // Start timer to dismiss control layout;
      }
    } else {
      _timer?.cancel(); // Stop timer even it not counting
    }
  }

  void _startTimer() {
    _timer?.cancel(); // Stop timer even it not counting
    _controlLayoutCountdown = _controlLayoutTimeout; // Reset
    _timer = Timer.periodic(const Duration(seconds: 1), _callback);
  }

  void _callback(Timer timer) {
    if (_controlLayoutCountdown.inSeconds == 0) {
      state = state.copyWith(showControlLayout: false);
      timer.cancel();
    } else {
      final seconds = _controlLayoutCountdown.inSeconds - 1;
      _controlLayoutCountdown = Duration(seconds: seconds);
    }
  }

  GesturePosition _gesturePosition(double width, double dx) {
    if (dx < width * .3) {
      return GesturePosition.left;
    }
    if (dx < width * .7) {
      return GesturePosition.center;
    }
    return GesturePosition.right;
  }

  void onDoubleTapDown(double width, double dx) {
    final tapPosition = _gesturePosition(width, dx);

    if (tapPosition == GesturePosition.center) {
      onPlayPause();
      return;
    }

    final ms1 = controller.value.position.inMilliseconds;
    final ms2 = _seekValue.inMilliseconds;

    late final Duration seekPosition;

    if (tapPosition == GesturePosition.left) {
      seekPosition = Duration(milliseconds: ms1 - ms2);
    } else {
      final ms3 = controller.value.duration.inMilliseconds;
      final ms4 = ms1 + ms2;
      if (ms4 < ms3) {
        seekPosition = Duration(milliseconds: ms1 + ms2);
      }
    }
    controller.seekTo(seekPosition);
  }

  void onPlayPause() {
    if (!state.isInitialized) return;

    if (state.isPlaying) {
      controller.pause();
    } else {
      controller.play();
      if (state.showControlLayout) {
        _startTimer();
      }
    }
  }

  void onSeek(double value) {
    final milliseconds = value * controller.value.duration.inMilliseconds;
    controller.seekTo(Duration(milliseconds: milliseconds.toInt()));
  }

  double get sliderValue =>
      controller.value.position.inMilliseconds /
      controller.value.duration.inMilliseconds;
}

final videoPlayerNotifierProvider =
    StateNotifierProvider.family<VideoPlayerNotifier, _State, String>(
        (ref, video) => VideoPlayerNotifier(ref, video));

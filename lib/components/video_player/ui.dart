import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/extensions/duration.dart';
import 'provider.dart';

class VideoPlayer extends ConsumerWidget {
  const VideoPlayer(this.video, {super.key});

  final String video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(videoPlayerNotifierProvider(video));
    final notifier = ref.read(videoPlayerNotifierProvider(video).notifier);
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: notifier.onTap,
        onDoubleTapDown: (value) =>
            notifier.onDoubleTapDown(width, value.globalPosition.dx),
        child: Stack(
          children: <Widget>[
            if (state.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: notifier.controller.value.aspectRatio,
                  child: CachedVideoPlayerPlus(notifier.controller),
                ),
              )
            else
              const Center(
                child: CircularProgressIndicator(),
              ),

            /// THE DOUBLE-TAP TO SEEK BACKWARD PORTION

            /// THE PLAY-PAUSE ICON
            AnimatedScale(
              duration: const Duration(milliseconds: 100),
              scale: state.showControlLayout ? 1 : 0,
              child: Center(
                child: IconButton(
                  onPressed: notifier.onPlayPause,
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.black26,
                    padding: EdgeInsets.all(12.0.sp),
                    iconSize: 40.0.sp,
                  ),
                  icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
                ),
              ),
            ),

            if (state.showControlLayout)
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  color: Colors.black38,
                  height: 148.0,
                  padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                  child: Row(
                    children: <Widget>[
                      Text(
                        state.position.toStr(),
                        style: const TextStyle(color: Colors.white),
                      ),
                      Expanded(
                        child: Slider(
                          value: notifier.sliderValue.isFinite
                              ? notifier.sliderValue
                              : 0,
                          onChanged: notifier.onSeek,
                        ),
                      ),
                      Text(
                        state.duration.toStr(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),

            /// THE DOUBLE-TAP TO SEEK FORWARD PORTION
          ],
        ),
      ),
    );
  }
}

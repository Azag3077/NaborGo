import 'dart:io';

import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/extensions/string.dart';

class VideoPlayerAz extends StatefulWidget {
  const VideoPlayerAz(this.video, {super.key});

  final String video;

  @override
  State<VideoPlayerAz> createState() => _VideoPlayerState();
}

class _VideoPlayerState extends State<VideoPlayerAz> {
  late CachedVideoPlayerPlusController _controller;

  @override
  void initState() {
    _initializePlayer();
    super.initState();
  }

  Future<void> _initializePlayer() async {
    if (widget.video.isUrl) {
      final uri = Uri.parse(widget.video);
      _controller = CachedVideoPlayerPlusController.networkUrl(uri);
    } else {
      final file = File(widget.video);
      _controller = CachedVideoPlayerPlusController.file(file);
    }

    await _controller.initialize();
    _controller.videoPlayerOptions;
    setState(() {});

    // _controller = CachedVideoPlayerPlusController.networkUrl(Uri.parse(
    //     'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'))
    //   ..initialize().then((_) => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          print('AZAG');
        },
        onDoubleTapDown: (value) {
          print('Azag');
          print(value.globalPosition.dx);
        },
        child: Stack(
          children: <Widget>[
            if (_controller.value.isInitialized)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: CachedVideoPlayerPlus(_controller),
                ),
              ),

            /// THE APP BAR
            SizedBox(
              height: 100,
              child: AppBar(
                centerTitle: false,
                title: const Text('Azag A'),
                backgroundColor: Colors.grey.shade700,
              ),
            ),

            /// THE DOUBLE-TAP TO SEEK BACKWARD PORTION
            Container(
              width: width * .3,
              color: Colors.red,
            ),

            /// THE PLAY-PAUSE ICON
            Center(
              child: IconButton(
                onPressed: () {},
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.black26,
                  padding: EdgeInsets.all(12.0.sp),
                  iconSize: 40.0.sp,
                ),
                icon: const Icon(Icons.play_arrow),
              ),
            ),

            /// THE DOUBLE-TAP TO SEEK FORWARD PORTION
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onDoubleTapDown: (value) {
                  print(value.globalPosition);
                },
                child: Container(
                  width: width * .3,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _controller.value.isPlaying
                ? _controller.pause()
                : _controller.play();
          });
        },
        child: Icon(
          _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
        ),
      ),
    );
  }
}

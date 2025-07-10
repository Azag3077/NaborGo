import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import 'provider.dart';

class CameraView extends ConsumerStatefulWidget {
  const CameraView({
    super.key,
    this.appBar,
    this.body,
    required this.onCapture,
    this.onFlashLight,
    this.onCameraLen,
    this.cutoutRect,
  });

  final AppBar? appBar;
  final Widget? body;
  final ValueChanged<Uint8List> onCapture;
  final VoidCallback? onFlashLight;
  final VoidCallback? onCameraLen;
  final Rect? cutoutRect;

  @override
  ConsumerState<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends ConsumerState<CameraView> {
  late CameraController _controller;
  final GlobalKey _cutoutKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final notifier = ref.read(cameraViewProvider.notifier);
    notifier.initialize().then((controller) => _controller = controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cameraViewProvider);
    final notifier = ref.read(cameraViewProvider.notifier);

    return Scaffold(
      appBar: widget.appBar,
      backgroundColor: Colors.black,
      body: Builder(
        builder: (BuildContext context) {
          if (!state.isInitialized) {
            return Center(
              child: CircularProgressIndicator(
                color: epicBlue,
                strokeCap: StrokeCap.round,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              ),
            );
          }

          return Stack(
            children: <Widget>[
              /// The Camera View

              SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.previewSize!.height,
                    height: _controller.value.previewSize!.width,
                    child: CameraPreview(_controller),
                  ),
                ),
              ),

              /// The overlay
              if (widget.body != null) widget.body!,

              /// The control button(s)
              Positioned(
                bottom: 48.0,
                left: 0,
                right: 0,
                child: OrientationBuilder(
                  builder: (context, orientation) {
                    if (orientation == Orientation.portrait) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.0.w,
                          vertical: 16.0.h,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            IconButton(
                              onPressed: notifier.toggleFlash,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black26,
                                foregroundColor: Colors.white,
                                iconSize: 20.0.sp,
                              ),
                              icon: Icon(
                                state.flashMode == FlashMode.off
                                    ? Icons.flash_on
                                    : Icons.flash_off,
                              ),
                            ),
                            FloatingActionButton(
                              onPressed: () => notifier.onCapture(
                                  context, widget.onCapture, widget.cutoutRect),
                              shape: const CircleBorder(),
                              child: state.isCapturing
                                  ? CircularProgressIndicator(
                                      color: epicBlue,
                                      strokeCap: StrokeCap.round,
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .primaryContainer,
                                    )
                                  : Icon(Icons.camera, size: 32.0.sp),
                            ),
                            IconButton(
                              onPressed: notifier.switchCamera,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black26,
                                foregroundColor: Colors.white,
                                iconSize: 20.0.sp,
                              ),
                              icon: const Icon(Icons.flip_camera_ios_outlined),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return Row(
                        children: <Widget>[
                          Text.rich(
                            style: TextStyle(
                              fontSize: 20.0.spMin,
                              fontWeight: FontWeight.w600,
                              height: (24 / 20).sp,
                              color: Colors.white,
                            ),
                            TextSpan(
                              text: 'Place the ',
                              children: <InlineSpan>[
                                TextSpan(
                                  text: 'Information Page of ID',
                                  style: TextStyle(color: epicBlue),
                                ),
                                const TextSpan(text: ' in the frame'),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

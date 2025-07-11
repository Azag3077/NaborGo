import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import 'provider.dart';

class CameraView extends ConsumerStatefulWidget {
  const CameraView({
    super.key,
    this.appBar,
    this.body,
    this.onFlashLight,
    this.onCameraLen,
    this.onCutoutRect,
    this.lensDirection = CameraLensDirection.back,
  });

  final AppBar? appBar;
  final Widget? body;
  final VoidCallback? onFlashLight;
  final VoidCallback? onCameraLen;
  final Rect? Function()? onCutoutRect;
  final CameraLensDirection lensDirection;

  @override
  ConsumerState<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends ConsumerState<CameraView> {
  final _previewKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    final notifier = ref.read(cameraViewProvider.notifier);

    WidgetsBinding.instance
        .addPostFrameCallback((_) => notifier.initialize(widget.lensDirection));
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(cameraViewProvider);
    final notifier = ref.read(cameraViewProvider.notifier);

    return Scaffold(
      appBar: widget.appBar,
      backgroundColor: Colors.black,
      body: async.when(
        error: (e, st) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(16.0.w),
              child: Text(
                'Error: $e',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(
            color: epicBlue,
            strokeCap: StrokeCap.round,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          ),
        ),
        data: (data) {
          final controller = data.controller!;
          final size = controller.value.previewSize;
          final lensDirection = controller.value.description.lensDirection;

          return Stack(
            children: <Widget>[
              /// The Camera View
              SizedBox.expand(
                child: RepaintBoundary(
                  key: _previewKey,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: size?.height,
                      height: size?.width,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: lensDirection == CameraLensDirection.front
                            ? Matrix4.rotationY(pi)
                            : Matrix4.identity(),
                        child: CameraPreview(controller),
                      ),
                    ),
                  ),
                ),
              ),

              /// The overlay
              // if (widget.body != null && !data.isCapturing) widget.body!,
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
                                data.flashMode == FlashMode.torch
                                    ? Icons.flash_on
                                    : Icons.flash_off,
                              ),
                            ),
                            FloatingActionButton(
                              onPressed: () => notifier.onCapture(context,
                                  _previewKey, widget.onCutoutRect?.call()),
                              shape: const CircleBorder(),
                              child: data.isCapturing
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
                              icon:
                                  const Icon(Icons.flip_camera_ios_outlined),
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

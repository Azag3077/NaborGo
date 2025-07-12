import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';

class _State {
  const _State({
    this.controller,
    this.isCapturing = false,
    this.isFlashVisible = false,
    this.flashMode = FlashMode.off,
  });

  final CameraController? controller;
  final FlashMode flashMode;
  final bool isCapturing;
  final bool isFlashVisible;

  _State copyWith({
    CameraController? controller,
    FlashMode? flashMode,
    bool? isCapturing,
    bool? isFlashVisible,
  }) {
    return _State(
      controller: controller ?? this.controller,
      flashMode: flashMode ?? this.flashMode,
      isCapturing: isCapturing ?? this.isCapturing,
      isFlashVisible: isFlashVisible ?? this.isFlashVisible,
    );
  }
}

class _Notifier extends AutoDisposeAsyncNotifier<_State> {
  static List<CameraDescription> _cameras = [];
  CameraLensDirection _currentDirection = CameraLensDirection.back;

  @override
  Future<_State> build() async {
    ref.onDispose(_onDispose);

    if (_cameras.isEmpty) _cameras = await availableCameras();

    return await _initialize(_currentDirection);
  }

  Future<void> initialize(CameraLensDirection lensDirection) async {
    if (lensDirection == _currentDirection) return;

    await Future.delayed(const Duration(milliseconds: 300));
    await switchCamera();
  }

  void _onDispose() => state.value?.controller?.dispose();

  Future<_State> _initialize(CameraLensDirection direction) async {
    final camera = _cameras.firstWhere((c) => c.lensDirection == direction);
    final controller = CameraController(
      camera,
      ResolutionPreset.max,
      enableAudio: false,
    );
    await controller.initialize();

    return _State(controller: controller);
  }

  Future<void> switchCamera() async {
    final nextDirection = _currentDirection == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;

    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      _currentDirection = nextDirection;
      return await _initialize(nextDirection);
    });
  }

  Future<XFile?> takePicture() async {
    final controller = state.value?.controller;
    if (controller == null || !controller.value.isInitialized) return null;
    return controller.takePicture();
  }

  Future<void> toggleFlash([FlashMode? flashMode]) async {
    if (!state.hasValue) return;

    flashMode ??= state.value!.flashMode == FlashMode.off
        ? FlashMode.torch
        : FlashMode.off;
    state = AsyncValue.data(state.value!.copyWith(flashMode: flashMode));
    await state.value!.controller?.setFlashMode(flashMode);
  }

  Future<void> onCapture(
    BuildContext context,
    GlobalKey key,
    Rect? cutoutRect,
  ) async {
    if (!state.hasValue) return;
    if (state.value!.isCapturing) return;
    if (state.value!.controller == null) return;

    final controller = state.value!.controller!;
    state = AsyncValue.data(state.value!.copyWith(
      isCapturing: true,
      isFlashVisible: true,
    ));

    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final file = await controller.takePicture();
    await controller.pausePreview();
    await toggleFlash(FlashMode.off);
    await Future.delayed(const Duration(milliseconds: 400));

    final screenshot = await _capturePreviewFromFullScreenshot(key, pixelRatio);

    final croppedImage =
        await _cropFromFullScreenshot(screenshot, cutoutRect, pixelRatio);

    state = AsyncValue.data(state.value!.copyWith(isCapturing: false));

    if (!context.mounted) return;

    pop(context, (file.path, croppedImage));
  }

  Future<ui.Image?> _capturePreviewFromFullScreenshot(
    GlobalKey key,
    double pixelRatio,
  ) async {
    final boundary = key.currentContext?.findRenderObject();
    return await (boundary as RenderRepaintBoundary?)
        ?.toImage(pixelRatio: pixelRatio);
  }

  Future<Uint8List?> _cropFromFullScreenshot(
    ui.Image? image,
    Rect? rect,
    double pixelRatio,
  ) async {
    if (image == null || rect == null) return null;

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    final codec = await ui.instantiateImageCodec(
      pngBytes,
      targetWidth: image.width,
      targetHeight: image.height,
    );
    final frame = await codec.getNextFrame();
    final fullImage = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint();

    final srcRect = Rect.fromLTWH(
      rect.left * pixelRatio,
      rect.top * pixelRatio,
      rect.width * pixelRatio,
      rect.height * pixelRatio,
    );
    final dstRect = Rect.fromLTWH(0, 0, srcRect.width, srcRect.height);
    canvas.drawImageRect(fullImage, srcRect, dstRect, paint);

    final croppedImg = await recorder.endRecording().toImage(
          srcRect.width.toInt(),
          srcRect.height.toInt(),
        );

    final bytes = await croppedImg.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }
}

final cameraViewProvider =
    AutoDisposeAsyncNotifierProvider<_Notifier, _State>(_Notifier.new);

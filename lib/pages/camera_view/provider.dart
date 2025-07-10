import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

final cameraViewProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.flashMode = FlashMode.off,
    this.isInitialized = false,
    this.isCapturing = false,
    this.error,
    this.selectedCameraIndex = 0,
  });

  final FlashMode flashMode;
  final bool isInitialized;
  final bool isCapturing;
  final String? error;
  final int selectedCameraIndex;

  _State copyWith({
    FlashMode? flashMode,
    bool? isInitialized,
    bool? isCapturing,
    String? error,
    int? selectedCameraIndex,
  }) {
    return _State(
      error: error ?? this.error,
      flashMode: flashMode ?? this.flashMode,
      isInitialized: isInitialized ?? this.isInitialized,
      isCapturing: isCapturing ?? this.isCapturing,
      selectedCameraIndex: selectedCameraIndex ?? this.selectedCameraIndex,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  late List<CameraDescription> _cameras;
  CameraController? _controller;

  @override
  _State build() => const _State();

  Future<CameraController> initialize() async => _initCameras();

  Future<CameraController> _initCameras() async {
    _cameras = await availableCameras();
    return await _initCamera(_cameras.first);
  }

  Future<CameraController> _initCamera(CameraDescription description) async {
    _controller?.dispose();
    _controller = CameraController(description, ResolutionPreset.max);

    try {
      await _controller!.initialize();
      state = state.copyWith(isInitialized: true);
    } on CameraException catch (e) {
      state = state.copyWith(error: e.code);
      switch (e.code) {
        case 'CameraAccessDenied':
          // Handle access errors here.
          break;
        default:
          // Handle other errors here.
          break;
      }
    } catch (e) {
      state = state.copyWith(error: 'Some weird error occurred');
    }

    return _controller!;
  }

  Future<void> toggleFlash([FlashMode? flashMode]) async {
    flashMode ??=
        state.flashMode == FlashMode.off ? FlashMode.torch : FlashMode.off;
    state = state.copyWith(flashMode: flashMode);
    await _controller?.setFlashMode(state.flashMode);
  }

  void toggleCamera([FlashMode? flashMode]) {
    flashMode ??=
        state.flashMode == FlashMode.off ? FlashMode.torch : FlashMode.off;
    state = state.copyWith(flashMode: flashMode);
    _controller?.setFlashMode(state.flashMode);
  }

  void switchCamera() {
    if (_cameras.length < 2) return;

    final index = (state.selectedCameraIndex + 1) % _cameras.length;
    state = state.copyWith(selectedCameraIndex: index);
    _initCamera(_cameras.elementAt(index));
  }

  Future<void> onCapture(
    BuildContext context,
    ValueChanged<Uint8List>? callback,
    Rect? rect,
  ) async {
    if (state.isCapturing) return;
    if (_controller == null) return;

    state = state.copyWith(isCapturing: true);

    final file = await _controller!.takePicture();
    toggleFlash(FlashMode.off);
    await _controller!.pausePreview();
    // await Future.delayed(const Duration(seconds: 2));

    late final Uint8List output;

    if (rect == null) {
      output = await file.readAsBytes();
    } else {
      final msg = IsolateMessage(
        file: file,
        rectOnScreen: rect,
        previewSize: const Size(360.0, 480.0),
        previewOffset: Offset.zero,
      );
      output = await compute(cropToRect, msg);
    }

    state = state.copyWith(isCapturing: false);

    if (!context.mounted) return;

    callback?.call(output);
  }
}

Future<Uint8List> cropToRect(IsolateMessage msg) async {
  final rectOnScreen = msg.rectOnScreen;
  final previewSize = msg.previewSize;
  final previewOffset = msg.previewOffset;

  final bytes = await msg.file.readAsBytes();
  final image = img.decodeImage(bytes)!;

  final double scaleX = image.width / previewSize.width;
  final double scaleY = image.height / previewSize.height;

  // Adjust for the preview's offset on screen
  final double left = (rectOnScreen.left - previewOffset.dx) * scaleX;
  final double top = (rectOnScreen.top - previewOffset.dy) * scaleY;
  final double right = (rectOnScreen.right - previewOffset.dx) * scaleX;
  final double bottom = (rectOnScreen.bottom - previewOffset.dy) * scaleY;

  // Clamp and convert to integers
  final int cropX = left.clamp(0, image.width - 1).toInt();
  final int cropY = top.clamp(0, image.height - 1).toInt();
  final int cropWidth = (right - left).clamp(0, image.width - cropX).toInt();
  final int cropHeight = (bottom - top).clamp(0, image.height - cropY).toInt();

  final cropped = img.copyCrop(
    image,
    x: cropX,
    y: cropY,
    width: cropWidth,
    height: cropHeight,
  );

  return Uint8List.fromList(img.encodeJpg(cropped));
}

class IsolateMessage {
  const IsolateMessage({
    required this.file,
    required this.rectOnScreen,
    required this.previewSize,
    required this.previewOffset,
  });

  final XFile file;
  final Rect rectOnScreen;
  final Size previewSize;
  final Offset previewOffset;
}

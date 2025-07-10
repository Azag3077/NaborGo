import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image/image.dart' as img_pkg;

import '../../routers/router.dart';
import '../kyc_step_4_confirm_photo/page.dart';

final kycStep3TakePhotoPageProvider =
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
    String? error, int? selectedCameraIndex,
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
  RRect? _cutoutRRect;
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

  void onHoleCalculated(RRect rRect) => _cutoutRRect = rRect;

  Rect? get cutoutRect => _cutoutRRect?.outerRect;

  void toggleFlash([FlashMode? flashMode]) {
    flashMode ??=
        state.flashMode == FlashMode.off ? FlashMode.torch : FlashMode.off;
    state = state.copyWith(flashMode: flashMode);
    _controller?.setFlashMode(state.flashMode);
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

  Future<void> onCapture(BuildContext context, Uint8List result) async {

    const routeName = KycStep4ConfirmYourPhotoPage.routeName;
    pushReplacementNamed(context, routeName, arguments: result);
    return;
    state = state.copyWith(isCapturing: true);
    final file = await _controller?.takePicture();

    // // Read image bytes
    final raw = await file?.readAsBytes();
    if (raw == null || _cutoutRRect == null) return;

    final img = img_pkg.decodeImage(raw);
    if (img == null) return;

    final previewSize = _controller!.value.previewSize!;
    // final scaleX = img.width / previewSize.width; // Note: previewSize.height
    // final scaleY = img.height / previewSize.height; // and width are flipped
    final scaleX = img.width / previewSize.height; // Note: previewSize.height
    final scaleY = img.height / previewSize.width; // and width are flipped

    final rect = _cutoutRRect!.outerRect;

    final cropX = (rect.left * scaleX).round();
    final cropY = (rect.top * scaleY).round();
    final cropWidth = (rect.width * scaleX).round();
    final cropHeight = (rect.height * scaleY).round();

    final cropped = img_pkg.copyCrop(
      img,
      x: cropX,
      y: cropY,
      width: cropWidth,
      height: cropHeight,
    );

    final output = img_pkg.encodeJpg(cropped);
    state = state.copyWith(isCapturing: false);
    toggleFlash(FlashMode.off);

    if (!context.mounted) return;

    pushNamed(context, KycStep4ConfirmYourPhotoPage.routeName,
        // arguments: output);
        arguments: img_pkg.encodeJpg(img));
  }

  Future<void> captureAndCrop(BuildContext context, GlobalKey cutoutKey) async {
    try {
      state = state.copyWith(isCapturing: true);
      // final picture = await _controller!.takePicture();
      // final imageBytes = await picture.readAsBytes();
      // final decoded = img_pkg.decodeImage(imageBytes)!;
      //
      // final RenderBox box = cutoutKey.currentContext!.findRenderObject() as RenderBox;
      // final size = box.size;
      // final position = box.localToGlobal(Offset.zero);
      // // final size = Size(324.0, 202.5);
      // // final position = Offset(18.0, 253.8);
      // // Size(324.0, 202.5);
      // // Offset(18.0, 349.8);
      // print(size);
      // print(position);
      // print(kToolbarHeight);
      // // return;
      // // File imageFile = File(imagePath); // path to the captured image
      // // img_pkg.Image capturedImage = img_pkg.decodeImage(imageFile.readAsBytesSync())!;
      //
      //
      // final screenSize = MediaQuery.of(context).size;
      // final scaleX = decoded.width / screenSize.width;
      // final scaleY = decoded.height / screenSize.height;
      // // final scaleX = decoded.width / 1.sw;
      // // final scaleY = decoded.height / 1.sh;
      //
      // final cropRect = Rect.fromLTWH(
      //   position.dx * scaleX,
      //   position.dy * scaleY,
      //   size.width * scaleX,
      //   size.height * scaleY,
      // );
      //
      // final cropped = img_pkg.copyCrop(
      //   decoded,
      //   x: cropRect.left.toInt(),
      //   y: cropRect.top.toInt(),
      //   width: cropRect.width.toInt(),
      //   height: cropRect.height.toInt(),
      // );

      final a = await _controller!.takePicture();



      // pushNamed(context, KycStep4ConfirmYourPhotoPage.routeName,
      //     // arguments: output);
      //     arguments: File(a.path));
      // return;
      final cropped = await takePictureAndCrop(_controller!);
      // return;
      state = state.copyWith(isCapturing: false);
      toggleFlash(FlashMode.off);

      if (!context.mounted) return;

      pushReplacementNamed(context, KycStep4ConfirmYourPhotoPage.routeName,
          // arguments: output);
          arguments: cropped!);

    } catch (e) {
      print("Capture error: $e");
    }
  }
}
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import 'package:image/image.dart' as img;

Future<File> cropImage(String imagePath, Rect crospRect) async {
  // Read the image file
  final File imageFile = File(imagePath);
  final Uint8List imageBytes = await imageFile.readAsBytes();

  // Decode the image
  final img_pkg.Image? originalImage = img_pkg.decodeImage(imageBytes);

  if (originalImage == null) {
    throw Exception('Failed to decode image');
  }

  // Crop the image using the provided rect
  print(originalImage.width);
  print(originalImage.height);
  Rect renderBoxRect = Rect.fromLTRB(18.0, 253.8 - 56, 342.0, 456.3 + 56);

// Step 1: Get screen size (logical pixels)
  Size screenSize = renderBoxRect.size;

// Step 2: Get image size (in pixels)
//   int imageWidth = originalImage.width;
//   int imageHeight = originalImage.height;
  int imageWidth = originalImage.width;
  int imageHeight = originalImage.height;

// Step 3: Scale factors
//   double scaleX = imageWidth / screenSize.width;
//   double scaleY = imageHeight / screenSize.height;
  double scaleX = imageWidth / 360;
  double scaleY = imageHeight / (710);

  print(['Az', 1.sw, 1.sh, kToolbarHeight]);

// Step 4: Scale the crop rect
  Rect scaledRect = Rect.fromLTRB(
  renderBoxRect.left * scaleX,
  renderBoxRect.top * scaleY,
  renderBoxRect.right * scaleX,
  renderBoxRect.bottom * scaleY,
  );

  print(scaledRect);
// Use `scaledRect` to crop the image properly


  final img_pkg.Image croppedImage = img_pkg.copyCrop(
    originalImage,
    x: scaledRect.left.toInt(),
    y: scaledRect.top.toInt(),
    width: scaledRect.width.toInt(),
    height: scaledRect.height.toInt(),
  );

  // Encode the cropped image back to bytes
  final Uint8List croppedBytes = Uint8List.fromList(img_pkg.encodeJpg(croppedImage));

  // Save the cropped image to a new file
  final String croppedImagePath = imagePath.replaceAll('.jpg', '_cropped.jpg');
  final File croppedFile = File(croppedImagePath);
  await croppedFile.writeAsBytes(croppedBytes);

  return croppedFile;
}

// Example usage in your camera capture function
Future<File?> takePictureAndCrop(CameraController controller) async {
  try {
    // Take the picture
    final XFile picture = await controller.takePicture();

    // Define your crop rectangle
    final Rect cropRect = Rect.fromLTRB(18.0, 253.8, 342.0, 456.3);

    // Crop the image
    final File croppedImage = await cropImage(picture.path, cropRect);

    print('Cropped image saved to: ${croppedImage.path}');

    // Now you can use the cropped image
    // For example, display it in an Image widget:
    // Image.file(croppedImage)

    return croppedImage;

  } catch (e) {
    print('Error taking picture or cropping: $e');
  }
  return null;
}
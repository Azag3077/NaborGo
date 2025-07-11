import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';
import '../kyc_step_6_capture_face/page.dart';
import '../kyc_step_7_confirm_face_id/page.dart';

final kycStep5CaptureFaceIdIntroPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.imagePath,
    this.croppedImage,
  });

  final String? imagePath;
  final Uint8List? croppedImage;

  _State copyWith({
    String? imagePath,
    Uint8List? croppedImage,
  }) {
    return _State(
      imagePath: imagePath ?? this.imagePath,
      croppedImage: croppedImage ?? this.croppedImage,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  Rect? _cutoutRRect;

  @override
  _State build() => const _State();

  void onHoleCalculated(Rect rect) => _cutoutRRect = rect;

  Rect? onCutoutRect() => _cutoutRRect;

  void reTakePhoto(BuildContext context) => onContinue(context, true);

  Future<void> onContinue(BuildContext context, [bool replace = false]) async {
    final result =
        await pushNamed(context, KycStep6TakeCaptureFacePage.routeName);

    if (!context.mounted || result is! (String, Uint8List?)) return;
    final (filePath, croppedImage) = result;

    state = state.copyWith(croppedImage: croppedImage, imagePath: filePath);
    if (!context.mounted) return;

    const routeName = KycStep7ConfirmFaceIdPage.routeName;

    if (!replace) return pushNamed(context, routeName).ignore();
    pushReplacementNamed(context, routeName);
  }
}

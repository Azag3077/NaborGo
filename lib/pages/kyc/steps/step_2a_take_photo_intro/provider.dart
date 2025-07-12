import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../routers/router.dart';
import '../step_2b_take_photo/page.dart';
import '../step_3_confirm_id_photos/page.dart';

final kycStep2aTakePhotoIntroPageProvider =
    AutoDisposeNotifierProvider<_Notifier, _State>(_Notifier.new);

class _State {
  const _State({
    this.frontImagePath,
    this.backImagePath,
    this.frontCroppedImage,
    this.backCroppedImage,
  });

  final String? frontImagePath;
  final String? backImagePath;
  final Uint8List? frontCroppedImage;
  final Uint8List? backCroppedImage;

  _State copyWith({
    String? frontImagePath,
    String? backImagePath,
    Uint8List? frontCroppedImage,
    Uint8List? backCroppedImage,
  }) {
    return _State(
      frontImagePath: frontImagePath ?? this.frontImagePath,
      backImagePath: backImagePath ?? this.backImagePath,
      frontCroppedImage: frontCroppedImage ?? this.frontCroppedImage,
      backCroppedImage: backCroppedImage ?? this.backCroppedImage,
    );
  }
}

class _Notifier extends AutoDisposeNotifier<_State> {
  bool _isUpdatingFront = true;

  @override
  _State build() => const _State();

  void takePhoto(BuildContext context, bool isFront) {
    _isUpdatingFront = isFront;

    onContinue(context, true);
  }

  Future<void> onContinue(BuildContext context, [bool replace = false]) async {
    final result = await pushNamed(context, KycStep2bTakePhotoPage.routeName);

    if (!context.mounted || result is! (String, Uint8List?)) return;
    final (filePath, croppedImage) = result;

    state = state.copyWith(
      frontCroppedImage: _isUpdatingFront ? croppedImage : null,
      backCroppedImage: _isUpdatingFront ? null : croppedImage,
      frontImagePath: _isUpdatingFront ? filePath : null,
      backImagePath: _isUpdatingFront ? null : filePath,
    );
    if (!context.mounted) return;

    const routeName = KycStep3ConfirmYourPhotoPage.routeName;

    if (!replace) return pushNamed(context, routeName).ignore();
    pushReplacementNamed(context, routeName);
  }
}

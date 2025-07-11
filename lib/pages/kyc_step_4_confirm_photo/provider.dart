import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';
import '../kyc_step_2_take_photo_intro/provider.dart';
import '../kyc_step_5_capture_face_id_intro/page.dart';

final kycStep4ConfirmYourPhotoPageProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  void onConfirm(BuildContext context) =>
      pushNamed(context, KycStep5CaptureFaceIdIntroPage.routeName);

  void onCapture(BuildContext context, bool isFront) => _ref
      .read(kycStep2TakePhotoIntroPageProvider.notifier)
      .takePhoto(context, isFront);
}

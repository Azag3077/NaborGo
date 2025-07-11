import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';
import '../kyc_step_5_capture_face_id_intro/page.dart';
import '../kyc_step_5_capture_face_id_intro/provider.dart';

final kycStep7ConfirmFaceIdPageProvider = Provider((ref) => _Provider(ref));

class _Provider {
  _Provider(this._ref);

  final Ref _ref;

  void onConfirm(BuildContext context) =>
      pushNamed(context, KycStep5CaptureFaceIdIntroPage.routeName);

  void onCapture(BuildContext context) => _ref
      .read(kycStep5CaptureFaceIdIntroPageProvider.notifier)
      .reTakePhoto(context);
}

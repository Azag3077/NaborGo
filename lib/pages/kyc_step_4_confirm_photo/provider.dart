import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';
import '../kyc_step_3_take_photo/page.dart';
import '../kyc_step_5_capture_face_id_intro/page.dart';

final kycStep4ConfirmYourPhotoPageProvider = Provider((_) => _Provider());

class _Provider {
  void onConfirm(BuildContext context) =>
      pushNamed(context, KycStep5CaptureFaceIdIntroPage.routeName);

  void onRetake(BuildContext context) =>
      pushReplacementNamed(context, KycStep3TakePhotoPage.routeName);
}


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/router.dart';
import '../kyc_step_3_take_photo/page.dart';

final kycStep2CaptureFaceIdIntroPageProvider = Provider((_) => _Provider());

class _Provider {
  void onContinue(BuildContext context) =>
      pushNamed(context, KycStep3TakePhotoPage.routeName);
}

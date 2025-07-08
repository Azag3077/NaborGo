import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../kyc_step_1/page.dart';

final kycPageProvider = Provider((_) => _Provider());

class _Provider {
  void onContinue(BuildContext context) =>
      pushNamed(context, KycStep1.routeName);
}

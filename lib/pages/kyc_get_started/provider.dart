import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../kyc_step_1_doc_type_selection/page.dart';

final kycGetStartedPageProvider = Provider((_) => _Provider());

class _Provider {
  void onContinue(BuildContext context) =>
      pushNamed(context, KycStep1DocTypeSelectionPage.routeName);
}

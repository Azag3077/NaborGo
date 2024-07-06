import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/routes.dart';
import '../customer_registration_screen/screen.dart';
import '../vendor_registration_screen/screen.dart';
import 'components/providers.dart';

mixin OtpVerificationController on Widget {
  Future<void> onValidate(WidgetRef ref, String code, bool isCustomer) async {
    ref.read(isLoadingProvider.notifier).state = true;
    ref.read(hasErrorProvider.notifier).state = false;

    await Future.delayed(const Duration(seconds: 2));
    ref.read(isLoadingProvider.notifier).state = false;

    if (code != '123456') {
      ref.read(hasErrorProvider.notifier).state = true;
    } else if (ref.context.mounted) {
      pushTo(
        ref.context,
        isCustomer ? CustomerRegistrationScreen() : VendorRegistrationScreen(),
      );
    }
  }

  void onResendCode(WidgetRef ref) {
    ref.read(timerProvider.notifier).resetTimer();
  }

  void onContactSupport(BuildContext context) {}
}

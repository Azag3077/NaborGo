import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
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
      final routeName = isCustomer
          ? AppRoutes.customerReg.routeName
          : AppRoutes.vendorReg.routeName;

      pushNamed(ref.context, routeName);
    }
  }

  void onResendCode(WidgetRef ref) {
    ref.read(timerProvider.notifier).resetTimer();
  }

  void onContactSupport(BuildContext context) {}
}

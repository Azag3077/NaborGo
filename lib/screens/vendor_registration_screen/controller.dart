import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../../utils/spinner.dart';
import 'providers.dart';

mixin VendorRegistrationController on Widget {
  final _duration = const Duration(milliseconds: 300);
  final _curve = Curves.ease;

  void gotoNextPage(PageController pageController) =>
      pageController.nextPage(duration: _duration, curve: _curve);

  void gotoPreviousPage(PageController pageController) =>
      pageController.previousPage(duration: _duration, curve: _curve);

  Future<void> onContinue(
    WidgetRef ref,
    GlobalKey<FormState> formKey,
    PageController pageController,
  ) async {
    final currentIndex = ref.read(currentIndexProvider);

    if (currentIndex == 0) {
      _validatePage1(ref, formKey, pageController);
    } else if (currentIndex == 1) {
      // _validatePage2();
    }
  }

  void _validatePage1(
    WidgetRef ref,
    GlobalKey<FormState> formKey,
    PageController pageController,
  ) {
    ref.read(isValidatedProvider.notifier).state = true;

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    gotoNextPage(pageController);

    ref.read(isValidatedProvider.notifier).state = false;
  }

  Future<void> _validatePage2(
      WidgetRef ref, GlobalKey<FormState> formKey) async {
    ref.read(isValidatedProvider.notifier).state = true;

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    showSpinnerDialog(ref.context, canPop: false);
    await Future.delayed(const Duration(seconds: 2));

    if (ref.context.mounted) {
      pushReplacementNamed(ref.context, AppRoutes.successful.routeName);
    }
  }
}

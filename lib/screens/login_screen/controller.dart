import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'components/bottom_sheets.dart';
import 'providers.dart';

mixin LoginController on Widget {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();

  void initializeTextEditingListener(WidgetRef ref) {
    nameController.addListener(() => _textEditingListener(ref));
    passwordController.addListener(() => _textEditingListener(ref));
  }

  void disposeTextEditingControllers() {
    nameController.dispose();
    passwordController.dispose();
  }

  void _textEditingListener(WidgetRef ref) =>
      ref.read(disableActionButtonProvider.notifier).state =
          nameController.text.isEmpty || passwordController.text.isEmpty;

  void onLogin(WidgetRef ref) {
    ref.read(isValidatedProvider.notifier).state = true;

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }
    // pushTo(ref.context, const SuccessfulScreen());
    _showBiometricsBottomSheet(ref.context);
  }

  void _showBiometricsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      clipBehavior: Clip.hardEdge,
      builder: (BuildContext context) {
        return const BiometricsBottomSheet();
      },
    );
  }

  void onSignIn(BuildContext context) {}
}

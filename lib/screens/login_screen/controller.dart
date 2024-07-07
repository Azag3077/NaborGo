import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/app_routes.dart';
import '../../utils/spinner.dart';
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

  Future<void> onLogin(WidgetRef ref) async {
    ref.read(isValidatedProvider.notifier).state = true;

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    showSpinnerDialog(ref.context, canPop: false);
    await Future.delayed(const Duration(seconds: 2));

    if (ref.context.mounted) {
      pop(ref.context);
      _showBiometricsBottomSheet(ref.context);
    }
  }

  void _showBiometricsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      elevation: 0,
      clipBehavior: Clip.hardEdge,
      builder: (BuildContext context) {
        return BiometricsBottomSheet(
          onLater: () => _onLater(context),
          onEnable: () => _onEnable(context),
        );
      },
    );
  }

  void _onLater(BuildContext context) =>
      pushNamedAndRemoveUntil(context, AppRoutes.navigation.routeName);

  void _onEnable(BuildContext context) {}

  void onSignIn(BuildContext context) =>
      popUntil(context, AppRoutes.selectUserType.routeName);
}

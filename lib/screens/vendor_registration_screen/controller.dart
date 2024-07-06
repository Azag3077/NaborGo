import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/routes.dart';
import '../../utils/spinner.dart';
import '../successful_screen/screen.dart';
import 'providers.dart';

mixin RegistrationController on Widget {
  final formKey = GlobalKey<FormState>();
  final businessNameController = TextEditingController();
  final typeOfServiceController = TextEditingController();
  final stateController = TextEditingController();
  final localGovernmentController = TextEditingController();
  final streetAddressController = TextEditingController();

  void initializeTextEditingListener(WidgetRef ref) {
    businessNameController.addListener(() => _textEditingListener(ref));
    typeOfServiceController.addListener(() => _textEditingListener(ref));
    stateController.addListener(() => _textEditingListener(ref));
    localGovernmentController.addListener(() => _textEditingListener(ref));
    streetAddressController.addListener(() => _textEditingListener(ref));
  }

  void disposeTextEditingControllers() {
    businessNameController.dispose();
    typeOfServiceController.dispose();
    stateController.dispose();
    localGovernmentController.dispose();
    streetAddressController.dispose();
  }

  void _textEditingListener(WidgetRef ref) =>
      ref.read(disableActionButtonProvider.notifier).state =
          businessNameController.text.isEmpty ||
              typeOfServiceController.text.isEmpty ||
              stateController.text.isEmpty ||
              localGovernmentController.text.isEmpty ||
              streetAddressController.text.isEmpty;

  Future<void> onRegister(WidgetRef ref) async {
    ref.read(isValidatedProvider.notifier).state = true;

    if (!formKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();
      return;
    }

    showSpinnerDialog(ref.context, canPop: false);
    await Future.delayed(const Duration(seconds: 2));

    if (ref.context.mounted) {
      pushReplacement(ref.context, const SuccessfulScreen());
    }
  }
}

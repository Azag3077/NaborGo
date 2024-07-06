import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../routers/routes.dart';
import '../../utils/spinner.dart';
import '../successful_screen/screen.dart';
import 'providers.dart';

mixin RegistrationController on Widget {
  final formKey = GlobalKey<FormState>();
  final firstnameController = TextEditingController();
  final lastnameController = TextEditingController();
  final emailController = TextEditingController();
  final password1Controller = TextEditingController();
  final password2Controller = TextEditingController();

  void initializeTextEditingListener(WidgetRef ref) {
    firstnameController.addListener(() => _textEditingListener(ref));
    lastnameController.addListener(() => _textEditingListener(ref));
    emailController.addListener(() => _textEditingListener(ref));
    password1Controller.addListener(() => _textEditingListener(ref));
    password2Controller.addListener(() => _textEditingListener(ref));
  }

  void disposeTextEditingControllers() {
    firstnameController.dispose();
    lastnameController.dispose();
    emailController.dispose();
    password1Controller.dispose();
    password2Controller.dispose();
  }

  void _textEditingListener(WidgetRef ref) =>
      ref.read(disableActionButtonProvider.notifier).state =
          firstnameController.text.isEmpty ||
              lastnameController.text.isEmpty ||
              emailController.text.isEmpty ||
              password1Controller.text.isEmpty ||
              password2Controller.text.isEmpty;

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

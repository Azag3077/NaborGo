import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_bar.dart';
import '../../../components/buttons.dart';
import '../../../constants/text_constants.dart';
import '../../../services/models/user.dart';
import '../components/registration_form_fields.dart';
import '../provider.dart';

class CustomerRegistrationScreen extends ConsumerWidget {
  const CustomerRegistrationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(registrationNotifierProvider);
    final notifier = ref.read(registrationNotifierProvider.notifier);

    return Scaffold(
      appBar: CustomAppBar(
        title: Work4MeText.customerReg,
        subtitle: Work4MeText.customerRegSub,
        onSkip: () => notifier.onSkip(context, Role.customer),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            const Expanded(child: RegistrationFormFields(Role.customer)),
            SizedBox(height: 12.0.h),
            CustomFilledButton(
              text: Work4MeText.register,
              isDisabled: notifier.shouldDisable1,
              onPressed: () => notifier.onCustomerRegister(context),
              disabledToastMessage: 'Please fill all fields',
            ),
          ],
        ),
      ),
    );
  }
}

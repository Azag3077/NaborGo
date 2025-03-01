import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/validators.dart';
import 'providers.dart';

class ResetPasswordScreen extends ConsumerWidget {
  const ResetPasswordScreen({super.key});

  static const routeName = 'reset-password';
  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(loginNotifierProvider);
    final notifier = ref.read(loginNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Text('Reset password'),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              8.0.verticalSpace,
              const Text(
                'Enter your registered email. '
                'We will send you link to reset your password.',
              ),
              16.0.verticalSpace,
              CustomTextFormField(
                label: Work4MeText.email,
                hintText: Work4MeText.emailHintText,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                validator: Validator.validateEmail,
                onChanged: notifier.updateEmail,
              ),
              8.0.verticalSpace,
              CustomFilledButton(
                text: 'Continue',
                isLoading: isLoading,
                onPressed: isLoading
                    ? null
                    : () => notifier.onContinue(context, _formKey),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 32.0.w,
          vertical: 24.0.h,
        ),
        child: Text(
          'By using Work For Me, you agree to the Terms and Privacy Policy.',
          style: Work4MeTextStyle.caption1Regular,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

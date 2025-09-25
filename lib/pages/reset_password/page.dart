import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/text.dart';
import '../../components/text_fields.dart';
import '../../constants/text_constants.dart';
import '../../core/extensions/string.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class ResetPasswordScreen extends ConsumerWidget {
  const ResetPasswordScreen({super.key});

  static const routeName = 'reset-password';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(resetPasswordPageNotifierProvider);
    final notifier = ref.read(resetPasswordPageNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Text('Reset password'),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Column(
          children: <Widget>[
            8.0.verticalSpace,
            const Text(
              'Enter your registered email. '
              'We will send a reset code to your email.',
            ),
            16.0.verticalSpace,
            AutofillGroup(
              child: CustomTextFormField(
                label: Work4MeText.email,
                hintText: Work4MeText.emailHintText,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validator.validateEmail,
                autofillHints: const [AutofillHints.email],
                onChanged: (value) => notifier.updateState(email: value),
              ),
            ),
            8.0.verticalSpace,
            CustomFilledButton(
              text: 'Continue',
              isLoading: state.isLoading,
              isDisabled: state.email.isNotEmail,
              onPressed: () => notifier.onContinue(context),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

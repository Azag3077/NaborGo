import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../core/extensions/animation.dart';
import '../../../core/extensions/string.dart';
import '../components/progress_bar.dart';
import '../providers/base_provider.dart';

class EmailView extends ConsumerWidget {
  const EmailView(this.email, {super.key});

  final String? email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    final email = state.email ?? this.email;
    final (p1, p2) = (state.password1, state.password2);

    return Scaffold(
      body: AutofillGroup(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 24.0.h,
          ),
          children: <Widget>[
            CustomTextFormField(
              label: 'Email',
              hintText: 'Enter email',
              labelIcon: Icons.email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              initialValue: email,
              onChanged: notifier.onEmailChanged,
              textInputAction: TextInputAction.next,
            ),
            CustomTextFormField(
              label: 'Password',
              labelIcon: Icons.lock,
              hintText: 'Enter password',
              keyboardType: TextInputType.visiblePassword,
              onChanged: notifier.onPassword1Changed,
              initialValue: state.password1,
              obscureText: state.obscurePassword,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                onPressed: notifier.togglePasswordVisibility,
                icon: SvgPicture.asset(
                  state.obscurePassword
                      ? Work4MeSvgAssets.eyeSlash
                      : Work4MeSvgAssets.eye,
                ),
              ),
            ),
            CustomTextFormField(
              label: 'Confirm Password',
              labelIcon: Icons.lock,
              hintText: 'Re-enter password',
              keyboardType: TextInputType.visiblePassword,
              initialValue: state.password2,
              onChanged: notifier.onPassword2Changed,
              obscureText: state.obscurePassword,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                onPressed: notifier.togglePasswordVisibility,
                icon: SvgPicture.asset(
                  state.obscurePassword
                      ? Work4MeSvgAssets.eyeSlash
                      : Work4MeSvgAssets.eye,
                ),
              ),
            ),
            PasswordStrengthProgressBar(
              p1,
              p1.isNotEmpty && p2.isNotEmpty && p1 == p2,
            ),
            48.0.verticalSpace,
            AppButton.filled(
              onPressed:
                  email == null || email.isNotEmail || p1.length < 7 || p1 != p2
                      ? null
                      : () => notifier.onSendVerification(context, true, true),
              isLoading: state.isLoading,
              mainAxisSize: MainAxisSize.max,
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              text: 'Create an account',
            ).animateBaseButton(),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

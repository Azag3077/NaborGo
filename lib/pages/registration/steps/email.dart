import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../core/extensions/animation.dart';
import '../../../core/extensions/string.dart';
import '../components/progress_bar.dart';

class EmailView extends StatelessWidget {
  const EmailView({
    super.key,
    required this.email,
    required this.password1,
    required this.password2,
    required this.onEmailChanged,
    required this.onPassword1Changed,
    required this.onPassword2Changed,
    required this.obscurePassword,
    required this.togglePasswordVisibility,
    required this.isLoading,
    required this.onActionButton,
  });

  final String? email;
  final String password1;
  final String password2;
  final bool obscurePassword;
  final ValueChanged<String> onEmailChanged;
  final ValueChanged<String> onPassword1Changed;
  final ValueChanged<String> onPassword2Changed;
  final VoidCallback togglePasswordVisibility;
  final bool isLoading;
  final VoidCallback onActionButton;

  @override
  Widget build(BuildContext context) {
    final (p1, p2) = (password1, password2);

    return AutofillGroup(
      child: Column(
        children: <Widget>[
          CustomTextFormField(
            label: 'Email',
            hintText: 'Enter email',
            labelIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            initialValue: email,
            onChanged: onEmailChanged,
            textInputAction: TextInputAction.next,
          ),
          CustomTextFormField(
            label: 'Password',
            labelIcon: Icons.lock,
            hintText: 'Enter password',
            keyboardType: TextInputType.visiblePassword,
            onChanged: onPassword1Changed,
            initialValue: password1,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: togglePasswordVisibility,
              icon: SvgPicture.asset(
                obscurePassword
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
            initialValue: password2,
            onChanged: onPassword2Changed,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: togglePasswordVisibility,
              icon: SvgPicture.asset(
                obscurePassword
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
                email == null || email!.isNotEmail || p1.length < 7 || p1 != p2
                    ? null
                    : onActionButton,
            isLoading: isLoading,
            mainAxisSize: MainAxisSize.max,
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Create an account',
          ).animateBaseButton(),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text.dart';
import '../../../components/text_fields.dart';
import '../../../constants/asset_path.dart';
import '../../../core/extensions/animation.dart';
import '../../../core/extensions/string.dart';
import '../../../data/enums.dart';
import '../../../data/network/constants.dart';
import '../../../utils/validators.dart';
import '../components/progress_bar.dart';
import '../providers/base.dart';

class EmailView extends ConsumerWidget {
  const EmailView(this.email, {super.key, required this.role});

  final String? email;
  final Role role;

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
              validator: Validator.validatePassword1,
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
              validator: (value) =>
                  Validator.validatePassword2(value, state.password1),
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.0.r),
                boxShadow: [
                  BoxShadow(
                    color: (email == null ||
                            email.isNotEmail ||
                            p1.length < 8 ||
                            !p1.hasDigit ||
                            p1 != p2)
                        ? Colors.transparent
                        : const Color(0xFF066DD1).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: email == null ||
                        email.isNotEmail ||
                        p1.length < 8 ||
                        !p1.hasDigit ||
                        p1 != p2
                    ? null
                    : () =>
                        notifier.onSendVerification(context, true, true, true),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                      vertical: 16.0.h, horizontal: 24.0.w),
                  disabledForegroundColor: Colors.white,
                  backgroundColor: const Color(0xFF066DD1),
                  disabledBackgroundColor: const Color(0xFF8BB7F9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: state.isLoading
                    ? SizedBox(
                        height: 20.0.h,
                        width: 20.0.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.max,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 22.0.sp,
                          ),
                          SizedBox(width: 10.0.w),
                          Text(
                            'Create an account',
                            style: TextStyle(
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),
            ).animateBaseButton(),
          ],
        ),
      ),
      bottomNavigationBar: PrivacyPolicyText(
        termsUrl: role.isVendor ? vendorTermsUrl : customerTermsUrl,
      ),
    );
  }
}

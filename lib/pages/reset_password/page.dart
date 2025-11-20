import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: const Color(0xFF1F2937),
            size: 24.sp,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 8.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Icon
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF066DD1).withOpacity(0.1),
                      const Color(0xFF0EA5E9).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(
                  Icons.lock_reset_rounded,
                  size: 28.sp,
                  color: const Color(0xFF066DD1),
                ),
              ),
              SizedBox(height: 16.h),
              // Title
              Text(
                'Reset Password',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF1F2937),
                  letterSpacing: -0.8,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 12.h),
              // Description
              Text(
                'Enter your registered email address and we\'ll send you a reset code to help you get back into your account.',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 32.h),
              // Email field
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
              SizedBox(height: 24.h),
              // Continue button
              Container(
                height: 56.0.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: state.email.isNotEmail
                        ? [
                            const Color(0xFF066DD1).withOpacity(0.4),
                            const Color(0xFF0B5AB8).withOpacity(0.4),
                          ]
                        : [
                            const Color(0xFF066DD1),
                            const Color(0xFF0B5AB8),
                          ],
                  ),
                  borderRadius: BorderRadius.circular(14.0.r),
                  boxShadow: state.email.isNotEmail
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFF066DD1).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: state.isLoading || state.email.isNotEmail
                        ? null
                        : () => notifier.onContinue(context),
                    borderRadius: BorderRadius.circular(14.0.r),
                    child: Center(
                      child: state.isLoading
                          ? SizedBox(
                              width: 24.w,
                              height: 24.h,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Send Reset Code',
                                  style: TextStyle(
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20.sp,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

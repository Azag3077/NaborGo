import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../../data/enums.dart';
import '../../../data/network/constants.dart';
import '../../verify_otp/components/otp.dart';
import '../providers/base.dart';

class VerifyCodeView extends ConsumerWidget {
  const VerifyCodeView({
    super.key,
    required this.isEmail,
    required this.canSkip,
    this.shouldRegister = false,
    required this.role,
  });

  final bool isEmail;
  final bool canSkip;
  final bool shouldRegister;
  final Role role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    final code = isEmail ? state.emailCode : state.phoneCode;
    final provider = isEmail ? state.email : state.phone;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 24.w,
                vertical: 32.h,
              ),
              child: Column(
                children: [
                  // Header Icon
                  Container(
                    width: 80.w,
                    height: 80.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF066DD1).withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF066DD1).withOpacity(0.2),
                        width: 2.w,
                      ),
                    ),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 40.sp,
                      color: const Color(0xFF066DD1),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Title
                  Text(
                    'Verification Code',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  // Subtitle
                  Text(
                    'Enter the 4-digit code sent to',
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: const Color(0xFF6B7280),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    provider ?? '',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF066DD1),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 32.h),
                  VerifyOtpView(
                    code: code,
                    provider: provider ?? '',
                    countdown: state.countdown,
                    isLoading: state.isLoading,
                    buttonText: 'Verify Code',
                    isEmail: isEmail,
                    phoneVerificationMode: isEmail ? null : state.phoneVerificationMode,
                    onChanged: isEmail
                        ? notifier.onEmailCodeChanged
                        : notifier.onPhoneCodeChanged,
                    onCompleted: (_) =>
                        notifier.onVerifyCode(context, isEmail, shouldRegister),
                    onSend: () => notifier.onSendVerification(context, isEmail),
                    onSendWithMode: isEmail 
                        ? null 
                        : (mode) => notifier.onSendVerification(context, false, false, true, mode),
                    onSkip:
                        canSkip ? () => notifier.onSkip(context, shouldRegister) : null,
                  ),
                ],
              ),
            ),
          ),
          PrivacyPolicyText(
            termsUrl: role.isVendor ? vendorTermsUrl : customerTermsUrl,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.0.sp),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: (code.length == 4)
                    ? [
                        BoxShadow(
                          color: const Color(0xFF066DD1).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: FilledButton(
                onPressed: (code.length == 4)
                    ? () => notifier.onVerifyCode(context, isEmail, shouldRegister)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF066DD1),
                  disabledBackgroundColor: const Color(0xFFE5E7EB),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: const Color(0xFF9CA3AF),
                  minimumSize: Size(double.infinity, 56.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: state.isLoading
                    ? SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Verify Code',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 20.sp,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

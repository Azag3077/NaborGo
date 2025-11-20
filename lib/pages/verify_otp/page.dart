import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../core/extensions/string.dart';
import 'components/otp.dart';
import 'provider.dart';

class VerifyOtpPageArgs {
  const VerifyOtpPageArgs({
    required this.provider,
    this.onComplete,
    this.password,
    required this.forNewUser,
    this.expirationSeconds,
  });

  final String provider;
  final String? password;
  final bool forNewUser;
  final ValueChanged<String>? onComplete;
  final int? expirationSeconds;
}

class VerifyOtpPage extends ConsumerWidget {
  const VerifyOtpPage({super.key});

  static const routeName = 'verify-otp';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(verifyOtpPageProvider);
    final notifier = ref.read(verifyOtpPageProvider.notifier);

    final pageArgs =
        ModalRoute.settingsOf(context)!.arguments as VerifyOtpPageArgs;
    
    // Initialize timer with expiration seconds from args on first build
    if (state.countdown == 0 && pageArgs.expirationSeconds != null) {
      Future.microtask(() => notifier.startTimerWithSeconds(pageArgs.expirationSeconds!));
    } else if (state.countdown == 0) {
      Future.microtask(() => notifier.startTimer());
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('Verify OTP'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.sp),
              child: Column(
                spacing: 24.0.h,
                children: <Widget>[
                  VerifyOtpView(
                    provider: pageArgs.provider,
                    countdown: state.countdown,
                    isResending: state.isResending,
                    onChanged: notifier.onChanged,
                    onCompleted: (_) => notifier.onVerifyCode(
                      context,
                      pageArgs.provider,
                      pageArgs.password,
                      pageArgs.forNewUser,
                      pageArgs.onComplete,
                    ),
                    onSend: () => notifier.onSendVerification(
                      pageArgs.provider,
                      pageArgs.provider.isEmail,
                      pageArgs.forNewUser,
                      pageArgs.password,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const PrivacyPolicyText(),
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
                boxShadow: (state.code.length == 4)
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
                onPressed: (state.code.length == 4)
                    ? () => notifier.onVerifyCode(
                          context,
                          pageArgs.provider,
                          pageArgs.password,
                          pageArgs.forNewUser,
                          pageArgs.onComplete,
                        )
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

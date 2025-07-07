import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text.dart';
import '../../verify_otp/components/otp.dart';
import '../providers/base.dart';

class VerifyCodeView extends ConsumerWidget {
  const VerifyCodeView({
    super.key,
    required this.isEmail,
    required this.canSkip,
    this.shouldRegister = false,
  });

  final bool isEmail;
  final bool canSkip;
  final bool shouldRegister;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);

    final code = isEmail ? state.emailCode : state.phoneCode;
    final provider = isEmail ? state.email : state.phone;

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
        child: VerifyOtpView(
          code: code,
          provider: provider ?? '',
          countdown: state.countdown,
          isLoading: state.isLoading,
          buttonText: 'Verify OTP',
          onChanged: isEmail
              ? notifier.onEmailCodeChanged
              : notifier.onPhoneCodeChanged,
          onCompleted: (_) =>
              notifier.onVerifyCode(context, isEmail, shouldRegister),
          onSend: () => notifier.onSendVerification(context, isEmail),
          onSkip:
              canSkip ? () => notifier.onSkip(context, shouldRegister) : null,
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

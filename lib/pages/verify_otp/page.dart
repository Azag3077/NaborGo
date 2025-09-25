import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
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
  });

  final String provider;
  final String? password;
  final bool forNewUser;
  final ValueChanged<String>? onComplete;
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
                  CustomFilledButton(
                    text: 'Verify OTP',
                    isLoading: state.isLoading,
                    isDisabled: state.code.length != 4,
                    onPressed: () => notifier.onVerifyCode(
                      context,
                      pageArgs.provider,
                      pageArgs.password,
                      pageArgs.forNewUser,
                      pageArgs.onComplete,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const PrivacyPolicyText(),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_style_constants.dart';
import '../../core/extensions/string.dart';
import '../../data/enums.dart';
import 'components/otp.dart';
import 'provider.dart';

class VerifyOtpPageArgs {
  const VerifyOtpPageArgs({
    required this.provider,
    this.onComplete,
    this.password,
  });

  final String provider;
  final String? password;
  final VoidCallback? onComplete;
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
    final verificationType = pageArgs.provider.isEmail
        ? VerificationType.email
        : VerificationType.phone;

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
                      pageArgs.onComplete,
                    ),
                    onSend: () => notifier.onSendVerification(
                      pageArgs.provider,
                      verificationType,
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
                      pageArgs.onComplete,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.0.w),
            child: Text(
              'By using NaborGo, you agree to the Terms and Privacy Policy.',
              style: Work4MeTextStyle.caption1Regular,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class GetStarted extends StatelessWidget {
  const GetStarted({super.key});

  Widget _buildListTile({
    required String leadingImage,
    required String title,
    required String subtitle,
  }) {
    return Column(
      children: <Widget>[
        ListTile(
          leading: Image.asset(leadingImage),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16.0.sp,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.0.sp,
              fontFamily: 'Roboto',
            ),
          ),
        ),
        const Divider(height: 0),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        12.0.verticalSpace,
        Text(
          "Let's get started",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24.0.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        4.0.verticalSpace,
        Text(
          'To ensure the security of your account and '
          'protect against fraud, we require you to '
          'complete our identity verification process',
          style: TextStyle(
            color: const Color(0xFF8D8A90),
            fontSize: 14.0.sp,
            height: 1.6,
          ),
        ),
        24.0.verticalSpace,
        _buildListTile(
          leadingImage: ImageAssetNames.idCard,
          title: 'Photo ID',
          subtitle: 'NIN, passport, driver’s '
              'license, voter’s card supported.',
        ),
        _buildListTile(
          leadingImage: ImageAssetNames.faceId,
          title: 'Face ID',
          subtitle: 'Confirm that the portrait matches the '
              'picture on the identification document.',
        ),
      ],
    );
  }
}

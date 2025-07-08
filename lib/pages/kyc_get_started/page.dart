import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/text.dart';
import '../../constants/asset_path.dart';
import 'provider.dart';

class KycGetStartedPage extends ConsumerWidget {
  const KycGetStartedPage({super.key});

  static const routeName = 'kyc-get-started';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(kycGetStartedPageProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('KYC'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: ListView(
        padding: EdgeInsets.all(20.spMin),
        children: <Widget>[
          12.0.verticalSpace,
          Align(
          alignment: Alignment.centerLeft,
            child: Text(
              "Let's get started",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.0.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          4.0.verticalSpace,
          Text(
            'To ensure the security of your account and '
            'protect against fraud, we require you to '
            'complete our identity verification process',
            style: TextStyle(
              color: const Color(0xFF8D8A90),
              fontSize: 14.0.spMin,
              height: 1.6,
            ),
          ),
          24.0.verticalSpace,
          const _ListTile(
            leadingImage: ImageAssetNames.idCard,
            title: 'Photo ID',
            subtitle: 'NIN, passport, driver’s '
                'license, voter’s card supported.',
          ),
          const _ListTile(
            leadingImage: ImageAssetNames.faceId,
            title: 'Face ID',
            subtitle: 'Confirm that the portrait matches the '
                'picture on the identification document.',
          ),
          48.0.verticalSpace,
          AppButton.filled(
            text: 'Continue',
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            onPressed: () => notifier.onContinue(context),
          ),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

class _ListTile extends StatelessWidget {
  const _ListTile({
    required this.leadingImage,
    required this.title,
    required this.subtitle,
  });

  final String leadingImage;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        ListTile(
          leading: Image.asset(leadingImage),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16.0.spMin,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              // fontSize: 12.0.spMin,
              fontSize: 12.0.spMin,
              fontFamily: 'Roboto',
            ),
          ),
          contentPadding: EdgeInsets.only(right: 12.0.w),
        ),
        const Divider(height: 0),
      ],
    );
  }
}

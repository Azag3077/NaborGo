import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_style_constants.dart';
import 'provider.dart';

class KycPage extends ConsumerWidget {
  const KycPage({super.key});

  static const routeName = 'kyc';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kycPageProvider);
    final notifier = ref.read(kycPageProvider.notifier);

    const titles = <String>[
      'KYC',
      'Select your ID type',
      'Upload a photo ID 1/4',
      'Confirm your photo 2/4',
      'Capture face ID 3/4',
      'Confirm your face ID 4/4',
      'Verify Identity',
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: Text(titles.elementAt(state.index)),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (state.index == 0) const GetStarted(),
                    32.0.verticalSpace,
                    CustomFilledButton(
                      text: 'Continue',
                      onPressed: () => notifier.onContinue(context),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0.w),
              child: Text(
                'By using Work For Me, you agree to the Terms and Privacy Policy.',
                style: Work4MeTextStyle.caption1Regular,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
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

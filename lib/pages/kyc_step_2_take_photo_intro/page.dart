import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/page_indicator.dart';
import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import 'provider.dart';

class KycStep2TakePhotoIntroPage extends ConsumerWidget {
  const KycStep2TakePhotoIntroPage({super.key});

  static const routeName = 'kyc-step-2-take-photo-intro';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(kycStep2TakePhotoIntroPageProvider);
    final notifier = ref.read(kycStep2TakePhotoIntroPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Upload a photo ID 1/4'),
            PageIndicator(
              length: 4,
              currentIndex: 0,
              fill: true,
              height: 4.0.h,
              activeWidth: 20.0.w,
              spacing: 9.0.w,
              activeColor: epicBlue,
              inactiveColor: const Color(0xFFD3D2D4),
              inactiveBorderColor: const Color(0xFFD3D2D4),
            ),
          ],
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            24.0.verticalSpace,

            /// Illustration
            Image.asset(ImageAssetNames.bigCard),

            SizedBox(height: 24.h),

            // Instructions
            Text(
              'Before you take your passport '
              'photo, please make sure that:',
              style: TextStyle(
                fontSize: 20.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16.h),

            // Bullet points
            const _BulletText("Your ID isn't expired"),
            const _BulletText('You take a clear photo'),
            const _BulletText('You capture your entire ID'),

            ///
            32.0.verticalSpace,
            AppButton.filled(
              text: 'Take Photo',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed: () => notifier.onContinue(context),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        spacing: 4.0.w,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('•', style: TextStyle(fontSize: 14.spMin)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14.spMin),
            ),
          ),
        ],
      ),
    );
  }
}

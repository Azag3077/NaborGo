import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../components/text.dart';
import '../../../../constants/asset_path.dart';
import '../../components/page_indicator.dart';
import 'provider.dart';

class KycStep2aTakePhotoIntroPage extends ConsumerWidget {
  const KycStep2aTakePhotoIntroPage({super.key});

  static const routeName = 'kyc-step-2a-take-photo-intro';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(kycStep2aTakePhotoIntroPageProvider);
    final notifier = ref.read(kycStep2aTakePhotoIntroPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Upload a government ID',
          currentStep: 2,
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
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.0.r),
                boxShadow: [
                  BoxShadow(
                    color: epicBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: () => notifier.onContinue(context),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                      vertical: 16.0.h, horizontal: 24.0.w),
                  disabledForegroundColor: Colors.white,
                  backgroundColor: epicBlue,
                  disabledBackgroundColor: disabledButtonBgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      'Take Photo',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8.0.w),
                    Icon(
                      Icons.camera_alt_rounded,
                      size: 20.0.sp,
                    ),
                  ],
                ),
              ),
            ).animateBaseButton(),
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

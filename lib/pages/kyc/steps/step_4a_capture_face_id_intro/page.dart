import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../components/text.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../components/page_indicator.dart';
import 'provider.dart';

class KycStep4aCaptureFaceIdIntroPage extends ConsumerWidget {
  const KycStep4aCaptureFaceIdIntroPage({super.key});

  static const routeName = 'kyc-step-4a-capture-face-id-intro';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(kycStep5CaptureFaceIdIntroPageProvider);
    final notifier = ref.read(kycStep5CaptureFaceIdIntroPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Capture face ID',
          currentStep: 4,
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          children: <Widget>[
            32.0.verticalSpace,

            /// Illustration
            Image.asset(ImageAssetNames.selfie),

            24.0.verticalSpace,

            // Instructions
            Text(
              'Facial recognition',
              style: TextStyle(
                fontSize: 20.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'In order to improve the success '
              'rate of face recognition, please '
              'follow these requirements below',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.0.spMin,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8D8A90),
              ),
            ),
            SizedBox(height: 16.h),

            // Bullet points
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                _IconText(
                  icon: ImageAssetNames.holdPhone,
                  label: 'Hold phone\nupright',
                ),
                _IconText(
                  icon: ImageAssetNames.sun,
                  label: 'Well-lit',
                ),
                _IconText(
                  icon: ImageAssetNames.emojiGlass,
                  label: 'Don’t occlude\nface',
                ),
              ],
            ),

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
                      'Continue',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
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

class _IconText extends StatelessWidget {
  const _IconText({
    required this.icon,
    required this.label,
  });

  final String label;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4.0.w,
      children: <Widget>[
        Container(
          padding: EdgeInsets.all(12.0.w),
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: epicBlue.withValues(alpha: .08),
          ),
          child: Image.asset(icon),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14.spMin),
        ),
      ],
    );
  }
}

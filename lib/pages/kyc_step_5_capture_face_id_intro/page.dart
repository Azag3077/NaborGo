import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/page_indicator.dart';
import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import 'provider.dart';

class KycStep5CaptureFaceIdIntroPage extends ConsumerWidget {
  const KycStep5CaptureFaceIdIntroPage({super.key});

  static const routeName = 'kyc-step-2-capture-face-id-intro';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(kycStep5CaptureFaceIdIntroPageProvider);
    final notifier = ref.read(kycStep5CaptureFaceIdIntroPageProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Capture face ID 3/4'),
            PageIndicator(
              length: 4,
              currentIndex: 2,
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
            AppButton.filled(
              text: 'Continue',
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

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/layout.dart';
import '../../components/page_indicator.dart';
import '../../components/text.dart';
import '../../constants/color_constants.dart';
import '../kyc_step_2_take_photo_intro/provider.dart';
import 'provider.dart';

class IDCardPlaceholder extends StatelessWidget {
  const IDCardPlaceholder({
    super.key,
    required this.label,
    required this.onCapture,
    this.onRetake,
    this.image,
    this.height = 180,
  });

  final String label;
  final Uint8List? image;
  final VoidCallback onCapture;
  final VoidCallback? onRetake;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = 12.0.r;

    return GestureDetector(
      onTap: image == null ? onCapture : null,
      child: CustomPaint(
        painter: DottedBorderPainter(
          radius: radius,
          color: borderColor,
        ),
        child: Container(
          height: height,
          alignment: image == null ? Alignment.center : Alignment.topRight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            image: image == null
                ? null
                : DecorationImage(
                    image: MemoryImage(image!),
                    fit: BoxFit.cover,
                  ),
          ),
          child: image == null
              ? Column(
                  spacing: 8.0,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 42.0.sp,
                      color: Colors.grey,
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                )
              : Padding(
                  padding: EdgeInsets.all(8.0.w),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.0.w,
                        vertical: 6.0.h,
                      ),
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onRetake ?? onCapture,
                    child: const Text('Retake', style: TextStyle(fontSize: 12)),
                  ),
                ),
        ),
      ),
    );
  }
}

class KycStep4ConfirmYourPhotoPage extends ConsumerWidget {
  const KycStep4ConfirmYourPhotoPage({super.key});

  static const routeName = 'kyc-step-4-confirm-your-photo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(kycStep2TakePhotoIntroPageProvider);
    final notifier = ref.read(kycStep4ConfirmYourPhotoPageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const FittedBox(
              child: Center(
                child: Text('Confirm your photo ID 2/4'),
              ),
            ),
            PageIndicator(
              length: 4,
              currentIndex: 1,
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
            IDCardPlaceholder(
              label: 'Tap to upload front of ID',
              image: state.frontCroppedImage,
              onCapture: () => notifier.onCapture(context, true),
              onRetake: () => notifier.onCapture(context, true),
            ),
            12.0.verticalSpace,
            IDCardPlaceholder(
              label: 'Tap to upload back of ID',
              image: state.backCroppedImage,
              onCapture: () => notifier.onCapture(context, false),
              onRetake: () => notifier.onCapture(context, false),
            ),
            24.0.verticalSpace,

            // Instructions
            Text(
              'After detected, you photo',
              style: TextStyle(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            14.0.verticalSpace,

            // Bullet points
            const _BulletText('Readable, clear and not blurry'),
            const _BulletText('Well-lit, not reflective, not too dark'),
            const _BulletText('ID occupies most of the image'),

            ///
            32.0.verticalSpace,

            Text(
              'Please confirm that',
              style: TextStyle(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            14.0.verticalSpace,
            const _BulletText('ID is not expired'),
            12.0.verticalSpace,

            AppButton.filled(
              text: 'Confirm',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed:
                  state.frontImagePath == null || state.backImagePath == null
                      ? null
                      : () => notifier.onConfirm(context),
            ),
            12.0.verticalSpace,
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

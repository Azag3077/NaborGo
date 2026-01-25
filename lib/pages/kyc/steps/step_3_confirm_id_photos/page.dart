import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../components/layout.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../components/page_indicator.dart';
import '../step_2a_take_photo_intro/provider.dart';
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

class KycStep3ConfirmYourPhotoPage extends ConsumerWidget {
  const KycStep3ConfirmYourPhotoPage({super.key});

  static const routeName = 'kyc-step-3-confirm-your-photo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(kycStep2aTakePhotoIntroPageProvider);
    final notifier = ref.read(kycStep3ConfirmYourPhotoPageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Confirm your government ID',
          currentStep: 3,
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

            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.0.r),
                boxShadow: [
                  BoxShadow(
                    color: (state.frontImagePath == null || state.backImagePath == null)
                        ? Colors.transparent
                        : epicBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed:
                    state.frontImagePath == null || state.backImagePath == null
                        ? null
                        : () => notifier.onConfirm(context),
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
                      'Confirm',
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8.0.w),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20.0.sp,
                    ),
                  ],
                ),
              ),
            ).animateBaseButton(),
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

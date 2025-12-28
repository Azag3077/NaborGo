import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/layout.dart';
import '../../../../components/text.dart';
import '../../../../constants/asset_path.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../components/page_indicator.dart';
import '../step_4a_capture_face_id_intro/provider.dart';
import 'provider.dart';

class IDCardPlaceholder extends StatelessWidget {
  const IDCardPlaceholder({
    super.key,
    required this.label,
    required this.onCapture,
    this.onRetake,
    this.image,
    this.height = 200,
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
          width: height,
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

class KycStep5ConfirmFaceIdPage extends ConsumerWidget {
  const KycStep5ConfirmFaceIdPage({super.key});

  static const routeName = 'kyc-step-5-confirm-face-id';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(kycStep5CaptureFaceIdIntroPageProvider);
    final notifier = ref.read(kycStep5ConfirmFaceIdPageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const KycPageTitle(
          title: 'Confirm your face ID',
          currentStep: 5,
        ),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          children: <Widget>[
            24.0.verticalSpace,

            /// Illustration
            IDCardPlaceholder(
              label: 'Tap to upload front of ID',
              image: state.croppedImage,
              onCapture: () => notifier.onCapture(context),
              onRetake: () => notifier.onCapture(context),
            ),
            16.0.verticalSpace,

            Image.asset(ImageAssetNames.searchCheck),

            24.0.verticalSpace,
            // Instructions
            Text(
              'Check quality',
              style: TextStyle(
                fontSize: 24.spMin,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Please make sure your face is not '
              'blurred or out of frame before continuing',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8D8A90),
              ),
            ),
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
                onPressed: () => notifier.onConfirm(context),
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
            AppButton.text(
              text: 'Retake',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed: () => notifier.onCapture(context),
            ),
            12.0.verticalSpace,
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

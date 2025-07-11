import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../components/layout.dart';
import '../../components/page_indicator.dart';
import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../kyc_step_5_capture_face_id_intro/provider.dart';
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

class KycStep7ConfirmFaceIdPage extends ConsumerWidget {
  const KycStep7ConfirmFaceIdPage({super.key});

  static const routeName = 'kyc-step-7-confirm-face-id';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.read(kycStep5CaptureFaceIdIntroPageProvider);
    final notifier = ref.read(kycStep7ConfirmFaceIdPageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          spacing: 4.0.w,
          children: <Widget>[
            const FittedBox(
              child: Center(
                child: Text('Confirm your face ID 4/4'),
              ),
            ),
            PageIndicator(
              length: 4,
              currentIndex: 3,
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

            AppButton.filled(
              text: 'Confirm',
              padding: EdgeInsets.symmetric(vertical: 14.0.h),
              mainAxisSize: MainAxisSize.max,
              onPressed: () => notifier.onConfirm(context),
            ),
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

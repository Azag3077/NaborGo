import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/snack_bar.dart';

final _photoPathProvider = StateProvider.autoDispose<String?>((_) => null);

class CustomerVerificationStep3FacePhotoPage extends ConsumerWidget {
  const CustomerVerificationStep3FacePhotoPage({super.key});

  static const routeName = 'customer-verification-step3-face-photo';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photoPath = ref.watch(_photoPathProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Step 3 of 3',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF6B7280),
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Face Photo',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F2937),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 48.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF066DD1),
                        Color(0xFF0B5AB8),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF066DD1).withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '100%',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Stack(
              children: [
                Container(
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 1.0,
                  child: Container(
                    height: 8.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF066DD1),
                          Color(0xFF0B5AB8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        toolbarHeight: 90.h,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1.h),
          child: Container(
            height: 1.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 18.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
          24.0.verticalSpace,
          Text(
            'Take a clear selfie. Make sure your face is clearly visible.',
            style: TextStyle(
              color: const Color(0xFF8D8A90),
              fontSize: 14.0.spMin,
              height: 1.6,
            ),
          ),
          32.0.verticalSpace,
            Center(
              child: InkWell(
                onTap: () async {
                  final picker = ImagePicker();
                  final image = await picker.pickImage(
                    source: ImageSource.camera,
                    preferredCameraDevice: CameraDevice.front,
                  );
                  if (image != null) {
                    ref.read(_photoPathProvider.notifier).state = image.path;
                  }
                },
                borderRadius: BorderRadius.circular(100.r),
                child: Container(
                  width: 200.w,
                  height: 200.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          photoPath != null ? epicBlue : Colors.grey.shade300,
                      width: photoPath != null ? 3 : 2,
                    ),
                    color: photoPath != null
                        ? epicBlue.withValues(alpha: 0.05)
                        : Colors.grey.shade100,
                  ),
                  child: photoPath != null
                      ? ClipOval(
                          child: Image.file(
                            File(photoPath),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Icon(
                          Icons.camera_alt,
                          size: 64.sp,
                          color: Colors.grey.shade400,
                        ),
                ),
              ),
            ),
            32.0.verticalSpace,
          if (photoPath == null)
            Center(
              child: Text(
                'Tap to take selfie',
                style: TextStyle(
                  fontSize: 14.spMin,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          48.0.verticalSpace,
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
              onPressed:
                  photoPath != null ? () => _onContinue(context, ref, photoPath) : null,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.0.h, horizontal: 24.0.w),
                disabledForegroundColor: Colors.white,
                backgroundColor: epicBlue,
                disabledBackgroundColor: disabledButtonBgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6.0.r),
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
                  SizedBox(width: 8.0.w),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20.0.sp,
                  ),
                ],
              ),
            ),
          ).animateBaseButton(),
          18.0.verticalSpace,
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }

  Future<void> _onContinue(
    BuildContext context,
    WidgetRef ref,
    String photoPath,
  ) async {
    showSpinnerDialog(context);

    final result = await DocumentsService.documentsPhoto(
      photoPath,
      resetStatusToPendingVerification: true,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      showSnackBar(result.error!.message, SnackBarType.error);
      return;
    }

    showSnackBar(
      'Identity verification submitted successfully! We\'ll review your documents and notify you once approved.',
      SnackBarType.success,
    );

    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

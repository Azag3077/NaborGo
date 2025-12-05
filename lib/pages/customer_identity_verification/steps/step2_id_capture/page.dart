import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/animation.dart';
import '../../../../data/models/documents.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/snack_bar.dart';
import '../step3_face_photo/page.dart';

final _frontIdPathProvider = StateProvider.autoDispose<String?>((_) => null);
final _backIdPathProvider = StateProvider.autoDispose<String?>((_) => null);

class CustomerVerificationStep2IdCapturePage extends ConsumerWidget {
  const CustomerVerificationStep2IdCapturePage({super.key});

  static const routeName = 'customer-verification-step2-id-capture';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DocumentType docType =
        ModalRoute.of(context)!.settings.arguments as DocumentType;
    final frontPath = ref.watch(_frontIdPathProvider);
    final backPath = ref.watch(_backIdPathProvider);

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
                          'Step 2 of 4',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF6B7280),
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Capture ${docType.text}',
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
                        '50%',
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
                    widthFactor: 0.50,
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
            'Take clear photos of both sides of your ${docType.text}',
            style: TextStyle(
              color: const Color(0xFF8D8A90),
              fontSize: 14.0.spMin,
              height: 1.6,
            ),
          ),
          32.0.verticalSpace,
            _PhotoCaptureButton(
              label: 'Front of ID',
              imagePath: frontPath,
              onTap: () async {
                final picker = ImagePicker();
                final image =
                    await picker.pickImage(source: ImageSource.camera);
                if (image != null) {
                  ref.read(_frontIdPathProvider.notifier).state = image.path;
                }
              },
            ),
            16.0.verticalSpace,
            _PhotoCaptureButton(
              label: 'Back of ID',
              imagePath: backPath,
              onTap: () async {
                final picker = ImagePicker();
                final image =
                    await picker.pickImage(source: ImageSource.camera);
                if (image != null) {
                  ref.read(_backIdPathProvider.notifier).state = image.path;
                }
              },
            ),
            if (frontPath != null && backPath != null) ...[
              24.0.verticalSpace,
              Row(
                children: [
                  Expanded(
                    child: _PreviewImage(imagePath: frontPath),
                  ),
                  16.0.horizontalSpace,
                  Expanded(
                    child: _PreviewImage(imagePath: backPath),
                  ),
                ],
              ),
            ],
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
              onPressed: frontPath != null && backPath != null
                  ? () => _onContinue(context, ref, docType, frontPath, backPath)
                  : null,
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
    DocumentType docType,
    String frontPath,
    String backPath,
  ) async {
    showSpinnerDialog(context);

    final result = await DocumentsService.uploadDocTypeAndID(
      idType: docType,
      frontId: frontPath,
      backId: backPath,
    );

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      showSnackBar(result.error!.message, SnackBarType.error);
      return;
    }

    pushNamed(context, CustomerVerificationStep3FacePhotoPage.routeName);
  }
}

class _PhotoCaptureButton extends StatelessWidget {
  const _PhotoCaptureButton({
    required this.label,
    required this.imagePath,
    required this.onTap,
  });

  final String label;
  final String? imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: hasImage ? epicBlue : Colors.grey.shade300,
            width: hasImage ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
          color: hasImage ? epicBlue.withValues(alpha: 0.05) : null,
        ),
        child: Row(
          children: [
            Icon(
              hasImage ? Icons.check_circle : Icons.camera_alt,
              color: hasImage ? epicBlue : Colors.grey.shade600,
              size: 28.sp,
            ),
            16.0.horizontalSpace,
            Expanded(
              child: Text(
                hasImage ? '$label - Captured' : label,
                style: TextStyle(
                  fontSize: 16.spMin,
                  fontWeight: hasImage ? FontWeight.w600 : FontWeight.w500,
                  color: hasImage ? epicBlue : Colors.grey.shade700,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 18.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewImage extends StatelessWidget {
  const _PreviewImage({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Image.file(
          File(imagePath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

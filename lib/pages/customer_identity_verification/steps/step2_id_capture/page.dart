import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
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
        title: Text('Capture ${docType.text}'),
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
          32.0.verticalSpace,
          AppButton.filled(
            text: 'Continue',
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            mainAxisSize: MainAxisSize.max,
            onPressed: frontPath != null && backPath != null
                ? () => _onContinue(context, ref, docType, frontPath, backPath)
                : null,
          ),
            12.0.verticalSpace,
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

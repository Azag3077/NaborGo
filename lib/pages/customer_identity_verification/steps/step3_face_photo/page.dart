import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../components/app_buttons.dart';
import '../../../../components/page_indicator.dart';
import '../../../../components/spinner.dart';
import '../../../../components/text.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../routers/app_routes.dart';
import '../../../../utils/snack_bar.dart';
import '../step4_bvn/page.dart';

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
          spacing: 4.0.w,
          children: <Widget>[
            const Text('Face Photo 3/4'),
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
          32.0.verticalSpace,
          AppButton.filled(
            text: 'Continue',
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            mainAxisSize: MainAxisSize.max,
            onPressed: photoPath != null
                ? () => _onContinue(context, ref, photoPath)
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
    String photoPath,
  ) async {
    showSpinnerDialog(context);

    final result = await DocumentsService.documentsPhoto(photoPath);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      showSnackBar(result.error!.message, SnackBarType.error);
      return;
    }

    pushNamed(context, CustomerVerificationStep4BvnPage.routeName);
  }
}

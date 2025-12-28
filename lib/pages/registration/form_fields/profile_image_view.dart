import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../components/text.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/animation.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../screens/image_viewer/page.dart';
import '../../vendor_profile/components/media_picker.dart';
import '../providers/base.dart';

class ProfileImageView extends ConsumerWidget {
  const ProfileImageView(this.profilePhoto, {super.key});

  final String? profilePhoto;

  void _onPreviewImage(BuildContext context) =>
      navigateWithFade(context, PhotoPreviewPage(imageUrls: [profilePhoto!]));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(registrationPageProvider);
    final notifier = ref.read(registrationPageProvider.notifier);
    final profilePhoto = state.profilePhoto ?? this.profilePhoto;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: 24.0.w,
            vertical: 32.0.h,
          ),
          children: <Widget>[
            // Welcome text
            Text(
              'Add your profile photo',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24.0.spMin,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
                height: 1.3,
              ),
            ),
            8.0.verticalSpace,
            Text(
              'Help customers recognize you',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15.0.spMin,
                fontWeight: FontWeight.w400,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
            24.0.verticalSpace,
            
            // Profile photo with decorative ring
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Decorative ring
                  Container(
                    width: 240.0.w,
                    height: 240.0.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: profilePhoto != null 
                            ? epicBlue.withOpacity(0.2)
                            : Colors.grey.shade200,
                        width: 2.0,
                      ),
                    ),
                  ),
                  // Profile image
                  Hero(
                    tag: profilePhoto ?? '',
                    child: GestureDetector(
                      onTap: profilePhoto != null ? () => _onPreviewImage(context) : null,
                      child: Container(
                        width: 200.0.w,
                        height: 200.0.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade100,
                          boxShadow: profilePhoto != null ? [
                            BoxShadow(
                              color: epicBlue.withOpacity(0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ] : [],
                        ),
                        child: ClipOval(
                          child: profilePhoto != null
                              ? ProfileImage(
                                  imageUrl: profilePhoto,
                                  dimension: 200.0.w,
                                )
                              : Icon(
                                  Icons.person_outline,
                                  size: 80.0.sp,
                                  color: Colors.grey.shade400,
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            20.0.verticalSpace,
            
            // Upload button
            Center(
              child: MediaPickerButton(
                pickerId: 'profile-photo',
                maxLength: 1,
                displayImage: false,
                preferredCameraDevice: CameraDevice.front,
                initialImages: profilePhoto != null ? {profilePhoto} : {},
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 14.0.h,
                    horizontal: 24.0.w,
                  ),
                  decoration: BoxDecoration(
                    color: profilePhoto != null 
                        ? Colors.grey.shade50
                        : epicBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(
                      color: profilePhoto != null 
                          ? Colors.grey.shade300
                          : epicBlue.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        profilePhoto != null 
                            ? Icons.edit_outlined
                            : Icons.upload_outlined,
                        size: 20.0.sp,
                        color: profilePhoto != null 
                            ? Colors.grey.shade700
                            : epicBlue,
                      ),
                      8.0.horizontalSpace,
                      Text(
                        profilePhoto != null ? 'Change Photo' : 'Upload Photo',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15.0.spMin,
                          color: profilePhoto != null 
                              ? Colors.grey.shade700
                              : epicBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                onChanged: (value) => notifier.updateProfilePhoto(value.last),
              ),
            ),
            
            if (profilePhoto == null) ...[
              16.0.verticalSpace,
              Container(
                padding: EdgeInsets.all(14.0.sp),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.blue.shade100,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade700,
                      size: 20.0.sp,
                    ),
                    12.0.horizontalSpace,
                    Expanded(
                      child: Text(
                        'A clear photo helps build trust with customers',
                        style: TextStyle(
                          fontSize: 13.0.spMin,
                          color: Colors.blue.shade900,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            20.0.verticalSpace,
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: (profilePhoto == null || state.isLoading)
                      ? Colors.transparent
                      : epicBlue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: profilePhoto == null ? null : notifier.moveToNext,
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
              child: state.isLoading
                  ? SizedBox(
                      height: 20.0.h,
                      width: 20.0.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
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
        ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

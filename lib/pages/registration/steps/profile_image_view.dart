import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../core/extensions/animation.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../screens/media_display/page.dart';
import '../../vendor_profile/components/media_picker.dart';

class ProfileImageView extends StatelessWidget {
  const ProfileImageView({
    super.key,
    this.profilePhoto,
    required this.isLoading,
    required this.onChanged,
    required this.onActionButton,
  });

  final String? profilePhoto;
  final bool isLoading;
  final ValueChanged<String> onChanged;
  final VoidCallback onActionButton;

  void _onPreviewImage(BuildContext context) =>
      navigateWithFade(context, PhotoPreviewPage(imageUrls: [profilePhoto!]));

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 18.0.h,
      children: <Widget>[
        Hero(
          tag: profilePhoto ?? '',
          child: ProfileImage(
            imageUrl: profilePhoto,
            dimension: 164.0.w,
            onTap: () => _onPreviewImage(context),
          ),
        ),
        MediaPickerButton(
          maxLength: 1,
          offset: Offset(0, 4.0.h),
          child: Row(
            spacing: 4.0.w,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                size: 20.0.sp,
                Icons.upload_outlined,
                color: Colors.grey.shade600,
              ),
              Text(
                'Upload Photo',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14.0.sp,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          onChanged: (value) => onChanged(value.last),
        ),
        1.0.verticalSpace,
        AppButton.text(
          text: 'Skip for now',
          foregroundColor: Colors.grey.shade600,
          onPressed: onActionButton,
        ),
        AppButton.filled(
          onPressed: profilePhoto == null ? null : onActionButton,
          isLoading: isLoading,
          mainAxisSize: MainAxisSize.max,
          padding: EdgeInsets.symmetric(vertical: 14.0.h),
          text: 'Continue',
        ).animateBaseButton(),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
import '../../../components/text.dart';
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
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 24.0.h,
        ),
        children: <Widget>[
          Center(
            child: Hero(
              tag: profilePhoto ?? '',
              child: ProfileImage(
                imageUrl: profilePhoto,
                // Increase displayed/capture area so users get a larger preview
                // and tap target when setting their profile photo.
                dimension: 220.0.w,
                onTap: () => _onPreviewImage(context),
              ),
            ),
          ),
          18.0.verticalSpace,
          Center(
            child: MediaPickerButton(
              pickerId: 'profile-photo',
              maxLength: 1,
              offset: Offset(0, 4.0.h),
              initialImages: profilePhoto != null ? {profilePhoto} : {},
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
                      fontSize: 14.0.spMin,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              onChanged: (value) => notifier.updateProfilePhoto(value.last),
            ),
          ),
          18.0.verticalSpace,
          AppButton.filled(
            onPressed: profilePhoto == null ? null : notifier.moveToNext,
            isLoading: state.isLoading,
            mainAxisSize: MainAxisSize.max,
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Continue',
          ).animateBaseButton(),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

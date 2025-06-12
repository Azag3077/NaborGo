import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../pages/account/components/profile_image.dart';
import '../../../utils/providers.dart';
import '../provider.dart';

class CustomerProfileScreen extends ConsumerWidget {
  const CustomerProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider)!;
    ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text(Work4MeText.editProfile),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    UserProfileImage(
                      imageUrl: userProfile.photoFileUri,
                      onUpdate: (int value) {},
                    ),
                    SizedBox(height: 40.0.h),
                    CustomTextFormField(
                      readOnly: true,
                      label: Work4MeText.firstName,
                      initialValue: userProfile.firstName,
                    ),
                    CustomTextFormField(
                      readOnly: true,
                      label: Work4MeText.lastName,
                      initialValue: userProfile.lastName,
                    ),
                    CustomTextFormField(
                      readOnly: true,
                      label: Work4MeText.email,
                      initialValue: userProfile.email,
                    ),
                    CustomTextFormField(
                      readOnly: true,
                      label: 'Phone',
                      initialValue: userProfile.phoneNumber,
                    ),
                  ],
                ),
              ),
            ),
            FilledButton(
              onPressed: () => notifier.onEditProfile(context),
              style: FilledButton.styleFrom(
                backgroundColor: epicBlue,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.0.r),
                ),
              ),
              child: const Text('Edit profile'),
            ),
            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}

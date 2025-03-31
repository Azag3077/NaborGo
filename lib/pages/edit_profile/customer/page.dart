import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../pages/account/components/profile_image.dart';
import '../../../utils/providers.dart';
import '../provider.dart';

class CustomerEditProfileScreen extends ConsumerStatefulWidget {
  const CustomerEditProfileScreen({super.key});

  @override
  ConsumerState<CustomerEditProfileScreen> createState() =>
      _CustomerEditProfileScreenState();
}

class _CustomerEditProfileScreenState
    extends ConsumerState<CustomerEditProfileScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final userProfile = ref.read(userProfileProvider)!;
    _emailController.text = userProfile.email;
    _phoneController.text = userProfile.phoneNumber;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProfile = ref.watch(userProfileProvider)!;
    ref.watch(editProfileNotifierProvider);
    final notifier = ref.read(editProfileNotifierProvider.notifier);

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
                      onTap: () => notifier.onEditProfile(context),
                      onEdit: () => notifier.onEditProfile(context),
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
                      label: Work4MeText.email,
                      hintText: Work4MeText.emailHintText,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      controller: _emailController,
                    ),
                    CustomTextFormField(
                      label: 'Phone',
                      hintText: 'Enter phone',
                      keyboardType: TextInputType.phone,
                      maxLength: 11,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      controller: _phoneController,
                    ),
                  ],
                ),
              ),
            ),
            FilledButton(
              onPressed: () => notifier.onSave(context),
              style: FilledButton.styleFrom(
                backgroundColor: epicBlue,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4.0.r),
                ),
              ),
              child: const Text('Save profile'),
            ),
            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}

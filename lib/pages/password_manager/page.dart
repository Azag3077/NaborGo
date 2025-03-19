import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text_fields.dart';
import '../../../constants/text_constants.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class PasswordManager extends ConsumerWidget {
  const PasswordManager({super.key});

  static const routeName = 'password-manager';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(passwordManagerNotifierProvider);
    final notifier = ref.read(passwordManagerNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text(Work4MeText.passwordManager),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: notifier.formKey,
                  child: Column(
                    children: <Widget>[
                      //////////////////////////////////////////////////////////
                      /// CHANGE PASSWORD PAGE
                      /////////////////////////////////////////////////////////
                      CustomTextFormField(
                        label: Work4MeText.currentPassword,
                        hintText: Work4MeText.currentPasswordHintText,
                        obscureText: state.isSecureOldPassword,
                        controller: notifier.oldPasswordController,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validateLoginPassword,
                        margin: EdgeInsets.zero,
                        suffixIcon: IconButton(
                          onPressed: notifier.toggleOldPasswordTextVisibility,
                          icon: state.isSecureOldPassword
                              ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                              : SvgPicture.asset(Work4MeSvgAssets.eye),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => notifier.onForgotPassword(context),
                          child: Text(
                            'Forgot password?',
                            style: TextStyle(color: epicBlue),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.0.h),
                      CustomTextFormField(
                        label: Work4MeText.newPassword,
                        hintText: Work4MeText.newPasswordHintText,
                        obscureText: state.isSecureNewPassword,
                        controller: notifier.newPasswordController,
                        textInputAction: TextInputAction.next,
                        validator: Validator.validatePassword1,
                        suffixIcon: IconButton(
                          onPressed: notifier.toggleNewPasswordTextVisibility,
                          icon: state.isSecureNewPassword
                              ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                              : SvgPicture.asset(Work4MeSvgAssets.eye),
                        ),
                      ),
                      CustomTextFormField(
                        label: Work4MeText.confirmNewPassword,
                        hintText: Work4MeText.confirmNewPasswordHintText,
                        obscureText: state.isSecureConfirmNewPassword,
                        controller: notifier.confirmNewPasswordController,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        suffixIcon: IconButton(
                          onPressed:
                              notifier.toggleConfirmPasswordTextVisibility,
                          icon: state.isSecureConfirmNewPassword
                              ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                              : SvgPicture.asset(Work4MeSvgAssets.eye),
                        ),
                        validator: (value) => Validator.validatePassword2(
                            value, notifier.confirmNewPasswordController.text),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            //////////////////////////////////////////////////////////
            /// CHANGE PASSWORD BUTTON
            /////////////////////////////////////////////////////////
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
              child: const Text('Save'),
            ),
            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}

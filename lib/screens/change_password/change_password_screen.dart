import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../components/app_bar.dart';
import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import 'provider.dart';

class ChangePasswordScreen extends ConsumerWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(changePasswordNotifierProvider);
    final notifier = ref.read(changePasswordNotifierProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.changePassword,
        subtitle: Work4MeText.fill,
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: Column(
                children: <Widget>[
                  //////////////////////////////////////////////////////////
                  /// CHANGE PASSWORD PAGE
                  /////////////////////////////////////////////////////////
                  CustomTextFormField(
                    obscureText: state.isSecureOldPassword,
                    hintText: Work4MeText.oneToThree,
                    controller: notifier.oldPasswordController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    labelText: Work4MeText.oldPassword,
                    suffixIcon: IconButton(
                      onPressed: notifier.toggleOldPasswordTextVisibility,
                      icon: state.isSecureOldPassword
                          ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                          : SvgPicture.asset(Work4MeSvgAssets.eye),
                    ),
                  ),
                  CustomTextFormField(
                    obscureText: state.isSecureNewPassword,
                    hintText: Work4MeText.oneToThree,
                    controller: notifier.newPasswordController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    labelText: Work4MeText.newPassword,
                    suffixIcon: IconButton(
                      onPressed: notifier.toggleNewPasswordTextVisibility,
                      icon: state.isSecureNewPassword
                          ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                          : SvgPicture.asset(Work4MeSvgAssets.eye),
                    ),
                  ),
                  CustomTextFormField(
                    obscureText: state.isSecureConfirmNewPassword,
                    hintText: Work4MeText.oneToThree,
                    controller: notifier.confirmNewPasswordController,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    labelText: Work4MeText.confirmNewPassword,
                    suffixIcon: IconButton(
                      onPressed: notifier.toggleConfirmPasswordTextVisibility,
                      icon: state.isSecureConfirmNewPassword
                          ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                          : SvgPicture.asset(Work4MeSvgAssets.eye),
                    ),
                  ),
                ],
              ),
            ),
            //////////////////////////////////////////////////////////
            /// CHANGE PASSWORD BUTTON
            /////////////////////////////////////////////////////////
            CustomFilledButton(
              text: Work4MeText.changePassword,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

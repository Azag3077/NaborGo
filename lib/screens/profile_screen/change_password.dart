import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../utils/app_bar.dart';
import '../../utils/buttons.dart';
import '../../utils/text_fields.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _isSecureOldPassword = true;
  bool _isSecureNewPassword = true;
  bool _isSecureConfirmNewPassword = true;
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmNewPasswordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: Work4MeText.changePassword,
        subtitle: Work4MeText.fill,
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //////////////////////////////////////////////////////////
            /// CHANGE PASSWORD PAGE
            /////////////////////////////////////////////////////////
            CustomTextFormField(
              obscureText: _isSecureOldPassword,
              hintText: Work4MeText.oneToThree,
              controller: oldPasswordController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.oldPassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isSecureOldPassword = !_isSecureOldPassword;
                  });
                },
                icon: _isSecureOldPassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
              ),
            ),
            CustomTextFormField(
              obscureText: _isSecureNewPassword,
              hintText: Work4MeText.oneToThree,
              controller: newPasswordController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.newPassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isSecureNewPassword = !_isSecureNewPassword;
                  });
                },
                icon: _isSecureNewPassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
              ),
            ),
            CustomTextFormField(
              obscureText: _isSecureConfirmNewPassword,
              hintText: Work4MeText.oneToThree,
              controller: confirmNewPasswordController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.confirmNewPassword,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isSecureConfirmNewPassword = !_isSecureConfirmNewPassword;
                  });
                },
                icon: _isSecureConfirmNewPassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
              ),
            ),
            // const Spacer(),
            SizedBox(height: 230.h),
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

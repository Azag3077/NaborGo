import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text_fields.dart';
import '../../../constants/text_constants.dart';
import '../../components/app_buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../core/extensions/animation.dart';
import '../../utils/validators.dart';
import '../registration/components/progress_bar.dart';
import 'provider.dart';

class PasswordManager extends ConsumerStatefulWidget {
  const PasswordManager({
    super.key,
    this.email,
    this.code,
  }) : _isReset = email != null;

  final String? email;
  final String? code;
  final bool _isReset;

  static const routeName = 'password-manager';

  @override
  ConsumerState<PasswordManager> createState() => _PasswordManagerState();
}

class _PasswordManagerState extends ConsumerState<PasswordManager> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(passwordManagerNotifierProvider);
    final notifier = ref.read(passwordManagerNotifierProvider.notifier);

    final p1 = state.password1;
    final p2 = state.password2;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title:
            Text(widget._isReset ? 'Create new password' : 'Password manager'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(20.0.sp),
          children: <Widget>[
            //////////////////////////////////////////////////////////
            /// CHANGE PASSWORD PAGE
            /////////////////////////////////////////////////////////
            if (!widget._isReset) ...[
              CustomTextFormField(
                label: Work4MeText.currentPassword,
                hintText: Work4MeText.currentPasswordHintText,
                obscureText: state.isSecureOldPassword,
                onChanged: notifier.updatePassword,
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
            ],
            CustomTextFormField(
              label: Work4MeText.newPassword,
              hintText: Work4MeText.newPasswordHintText,
              obscureText: state.isSecureNewPassword,
              onChanged: notifier.updateNewPassword,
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
              obscureText: state.isSecureNewPassword,
              onChanged: notifier.updateConfirmNewPassword,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              suffixIcon: IconButton(
                onPressed: notifier.toggleNewPasswordTextVisibility,
                icon: state.isSecureNewPassword
                    ? SvgPicture.asset(Work4MeSvgAssets.eyeSlash)
                    : SvgPicture.asset(Work4MeSvgAssets.eye),
              ),
              validator: (value) =>
                  Validator.validatePassword2(value, state.password1),
            ),
            PasswordStrengthProgressBar(
              p1,
              p1.isNotEmpty && p2.isNotEmpty && p1 == p2,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          constraints: const BoxConstraints(minHeight: 0),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: borderColor,
                spreadRadius: 2,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(16.0.w, 12.0.h, 16.0.w, 16.0.h),
          child: AppButton.filled(
            onPressed: () =>
                notifier.onSave(context, _formKey, widget.email, widget.code),
            padding: EdgeInsets.symmetric(vertical: 14.0.h),
            text: 'Save',
          ),
        ).animateBaseButton(),
      ),
    );
  }
}

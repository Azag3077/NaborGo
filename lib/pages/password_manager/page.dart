import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/text_fields.dart';
import '../../../constants/text_constants.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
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
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withOpacity(0.05),
        title:
            Text(widget._isReset ? 'Create new password' : 'Password manager'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.0.sp),
          children: <Widget>[
            // Info card
            Container(
              padding: EdgeInsets.all(16.0.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0.r),
                border: Border.all(
                  color: widget._isReset
                      ? const Color(0xFF34B233).withOpacity(0.1)
                      : const Color(0xFF066DD1).withOpacity(0.1),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.0.sp),
                    decoration: BoxDecoration(
                      color: widget._isReset
                          ? const Color(0xFF34B233).withOpacity(0.1)
                          : const Color(0xFF066DD1).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10.0.r),
                    ),
                    child: Icon(
                      widget._isReset ? Icons.lock_reset_rounded : Icons.lock_outline_rounded,
                      color: widget._isReset ? const Color(0xFF34B233) : const Color(0xFF066DD1),
                      size: 24.0.sp,
                    ),
                  ),
                  SizedBox(width: 12.0.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget._isReset ? 'Set your new password' : 'Update your password',
                          style: TextStyle(
                            fontSize: 15.0.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1D1D1D),
                          ),
                        ),
                        SizedBox(height: 4.0.h),
                        Text(
                          widget._isReset 
                              ? 'Choose a strong password to secure your account'
                              : 'Keep your account secure with a strong password',
                          style: TextStyle(
                            fontSize: 13.0.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.0.h),
            //////////////////////////////////////////////////////////
            /// CHANGE PASSWORD PAGE
            /////////////////////////////////////////////////////////
            if (!widget._isReset) ...[
              CustomTextFormField(
                label: Work4MeText.currentPassword,
                labelIcon: Icons.lock_outline,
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
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 4.0.w, vertical: 4.0.h),
                  ),
                  child: Text(
                    'Forgot password?',
                    style: TextStyle(
                      color: epicBlue,
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.0.h),
            ],
            CustomTextFormField(
              label: Work4MeText.newPassword,
              labelIcon: Icons.vpn_key_outlined,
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
              labelIcon: Icons.vpn_key_outlined,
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
            SizedBox(height: 16.0.h),
            // Security tips
            Container(
              padding: EdgeInsets.all(12.0.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF3FF),
                borderRadius: BorderRadius.circular(10.0.r),
                border: Border.all(
                  color: const Color(0xFF066DD1).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.tips_and_updates_outlined,
                    size: 18.0.sp,
                    color: const Color(0xFF066DD1),
                  ),
                  SizedBox(width: 10.0.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Password Tips',
                          style: TextStyle(
                            fontSize: 13.0.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF066DD1),
                          ),
                        ),
                        SizedBox(height: 4.0.h),
                        Text(
                          'Use at least 8 characters with a mix of letters, numbers & symbols',
                          style: TextStyle(
                            fontSize: 12.0.sp,
                            color: const Color(0xFF3B5998),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.0.sp),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: ((_formKey.currentState?.validate() ?? false) &&
                        (p1.isNotEmpty && p2.isNotEmpty && p1 == p2))
                    ? [
                        BoxShadow(
                          color: epicBlue.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: FilledButton(
                onPressed: ((_formKey.currentState?.validate() ?? false) &&
                        (p1.isNotEmpty && p2.isNotEmpty && p1 == p2))
                    ? () => notifier.onSave(context, _formKey, widget.email, widget.code)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: epicBlue,
                  disabledBackgroundColor: const Color(0xFFE5E7EB),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: const Color(0xFF9CA3AF),
                  minimumSize: Size(double.infinity, 56.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Save changes',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 20.sp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

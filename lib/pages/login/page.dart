import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const routeName = 'login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  @override
  void initState() {
    super.initState();
    final notifier = ref.read(loginNotifierProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) notifier.initState(context);
    });
  }

  Widget _buildDivider() {
    return Container(
      width: 58.0.w,
      height: 4.0.h,
      decoration: BoxDecoration(
        color: const Color(0xFF898989),
        borderRadius: BorderRadius.circular(2.0.h),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginNotifierProvider);
    final notifier = ref.read(loginNotifierProvider.notifier);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(Work4MeText.loginTitle),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.0.w),
        child: Form(
          key: notifier.formKey,
          child: AutofillGroup(
            child: Column(
              children: <Widget>[
                32.0.verticalSpace,
                CustomTextFormField(
                  label: Work4MeText.emailOrPhoneNumber,
                  hintText: Work4MeText.emailOrPhoneNumber,
                  controller: notifier.nameController,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (_) => Validator.validateEmailOrPhoneNumber(
                      notifier.nameController.text),
                ),
                CustomTextFormField(
                  label: Work4MeText.password,
                  hintText: Work4MeText.passwordHint,
                  controller: notifier.passwordController,
                  validator: (_) => Validator.validateLoginPassword(
                      notifier.passwordController.text),
                  obscureText: state.passwordObscureText,
                  autofillHints: const [AutofillHints.password],
                  suffixIcon: IconButton(
                    onPressed: notifier.toggleObscureText,
                    icon: SvgPicture.asset(state.passwordObscureText
                        ? Work4MeSvgAssets.eyeSlash
                        : Work4MeSvgAssets.eye),
                  ),
                ),
                8.0.verticalSpace,
                CustomFilledButton(
                  text: Work4MeText.login,
                  isDisabled: state.disableActionButton,
                  isLoading: state.isLoading,
                  disabledToastMessage: 'Please fill all required filled',
                  onPressed: () => notifier.onLogin(context),
                ),
                8.0.verticalSpace,
                TextButton(
                  onPressed: () => notifier.onForgotPassword(context),
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontSize: 14.0.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF121A2C),
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _buildDivider(),
                    8.0.horizontalSpace,
                    const Text('Or'),
                    8.0.horizontalSpace,
                    _buildDivider(),
                  ],
                ),
                const Spacer(),
                Image.asset(ImageAssetNames.fingerprint),
                SizedBox(height: 12.0.h),
                SizedBox(height: 16.0.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Text(Work4MeText.noAccountYet),
                    CustomTextButton(
                      text: Work4MeText.signUp,
                      onPressed: () => notifier.onSignIn(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 32.0.w,
          vertical: 24.0.h,
        ),
        child: Text(
          'By using Work For Me, you agree to the Terms and Privacy Policy.',
          style: Work4MeTextStyle.caption1Regular,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../components/buttons.dart';
import '../../components/text.dart';
import '../../components/text_fields.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../data/enums.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = 'login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  @override
  void initState() {
    super.initState();

    final notifier = ref.read(loginNotifierProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        notifier.initState(context);
      }
    });
  }

  Widget _orDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.0.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 1.0.h,
              color: const Color(0xFFCBCBCB),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0.w),
            child: Text(
              'or',
              style: TextStyle(
                fontSize: 12.0.spMin,
                color: const Color(0xFF6E7187),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.0.h,
              color: const Color(0xFFCBCBCB),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginNotifierProvider);
    final notifier = ref.read(loginNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text(Work4MeText.loginTitle),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
        children: <Widget>[
          // Header (more compact)
          Padding(
            padding: EdgeInsets.only(bottom: 8.0.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '👋 Welcome back',
                  style: TextStyle(
                    fontSize: 20.0.spMin,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                    letterSpacing: .2,
                  ),
                ),
                2.0.verticalSpace,
                Text(
                  'Sign in to continue',
                  style: TextStyle(
                    fontSize: 12.0.spMin,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // Form (tighter gaps)
          Form(
            key: notifier.formKey,
            child: AutofillGroup(
              child: Column(
                children: <Widget>[
                  CustomTextFormField(
                    label: Work4MeText.emailOrPhoneNumber,
                    hintText: Work4MeText.emailOrPhoneNumber,
                    controller: notifier.nameController,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.email],
                    validator: (_) => Validator.validateEmailOrPhoneNumber(
                      notifier.nameController.text,
                    ),
                    margin: EdgeInsets.only(bottom: 10.0.h),
                  ),
                  // Password + inline eye icon (kept) + compact "Forgot Password?"
                  CustomTextFormField(
                    label: Work4MeText.password,
                    hintText: Work4MeText.passwordHint,
                    controller: notifier.passwordController,
                    validator: (_) => Validator.validateLoginPassword(
                      notifier.passwordController.text,
                    ),
                    obscureText: state.passwordObscureText,
                    autofillHints: const <String>[AutofillHints.password],
                    suffixIcon: IconButton(
                      onPressed: notifier.toggleObscureText,
                      icon: SvgPicture.asset(
                        state.passwordObscureText
                            ? Work4MeSvgAssets.eyeSlash
                            : Work4MeSvgAssets.eye,
                      ),
                    ),
                    margin: EdgeInsets.zero,
                  ),
                  // Keep it visually "inline" by hugging the field closely
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => notifier.onForgotPassword(context),
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: EdgeInsets.only(top: 6.0.h),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: 13.0.spMin,
                          fontWeight: FontWeight.w600,
                          color: epicBlue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Primary action (reduced margin)
          8.0.verticalSpace,
          CustomFilledButton(
            text: Work4MeText.login,
            isDisabled: state.disableActionButton,
            isLoading: state.isLoading,
            disabledToastMessage: 'Please fill all required filled',
            onPressed: () => notifier.onLogin(context),
          ),

          // Divider (single line with "or")
          _orDivider(),

          // Social logins — unchanged logic, compact spacing
          if (Platform.isIOS)
            SocialButton(
              text: 'Continue with Apple',
              icon: ImageAssetNames.apple,
              isLoading: state.appleIsLoading,
              onPressed: () => notifier.handleSignIn(context, AuthType.apple),
            ),
          SocialButton(
            text: 'Continue with Facebook',
            icon: ImageAssetNames.facebook,
            isLoading: state.facebookIsLoading,
            onPressed: () => notifier.handleSignIn(context, AuthType.facebook),
          ),
          SocialButton(
            text: 'Continue with Google',
            icon: ImageAssetNames.google,
            isLoading: state.googleIsLoading,
            onPressed: () => notifier.handleSignIn(context, AuthType.google),
          ),

          // Bottom auth links (single line, compact)
          10.0.verticalSpace,
          Text.rich(
            textAlign: TextAlign.center,
            TextSpan(
              text: 'Don’t have an account? ',
              children: <InlineSpan>[
                ClickableTextSpan(
                  onTap: () => notifier.onSignUp(context, false),
                  text: 'Sign Up',
                ),
                const TextSpan(text: '  or  '),
                ClickableTextSpan(
                  onTap: () => notifier.onSignUp(context, true),
                  text: 'Continue as a guest',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: 8.0.h),
        child: const PrivacyPolicyText(),
      ),
    );
  }
}

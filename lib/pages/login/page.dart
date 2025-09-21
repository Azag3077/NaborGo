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
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text(Work4MeText.loginTitle),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16.0.w,
          24.0.h,
          16.0.w,
          24.0.h + MediaQuery.of(context).padding.bottom + 8.0.h,
        ),
        children: <Widget>[
          // --- Friendly header (hand first) ---
          Padding(
            padding: EdgeInsets.only(bottom: 12.0.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '👋 Welcome back',
                  style: TextStyle(
                    fontSize: 22.0.spMin,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                    letterSpacing: .2,
                  ),
                ),
                4.0.verticalSpace,
                Text(
                  'Sign in to continue',
                  style: TextStyle(
                    fontSize: 13.0.spMin,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // --- Login form ---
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
                    autofillHints: const [AutofillHints.email],
                    validator: (_) => Validator.validateEmailOrPhoneNumber(
                      notifier.nameController.text,
                    ),
                  ),
                  CustomTextFormField(
                    label: Work4MeText.password,
                    hintText: Work4MeText.passwordHint,
                    controller: notifier.passwordController,
                    validator: (_) => Validator.validateLoginPassword(
                      notifier.passwordController.text,
                    ),
                    obscureText: state.passwordObscureText,
                    autofillHints: const [AutofillHints.password],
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
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => notifier.onForgotPassword(context),
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0.r),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.0.w,
                          vertical: 4.0.h,
                        ),
                      ),
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(
                          fontSize: 14.0.spMin,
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

          14.0.verticalSpace,
          CustomFilledButton(
            text: Work4MeText.login,
            isDisabled: state.disableActionButton,
            isLoading: state.isLoading,
            disabledToastMessage: 'Please fill all required filled',
            onPressed: () => notifier.onLogin(context),
          ),

          // --- Divider ---
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                _buildDivider(),
                8.0.horizontalSpace,
                Padding(
                  padding: EdgeInsets.only(bottom: 3.5.h),
                  child: const Text('or'),
                ),
                8.0.horizontalSpace,
                _buildDivider(),
              ],
            ),
          ),

          // --- Social buttons ---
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

          // --- Footer CTA ---
          Padding(
            padding: EdgeInsets.only(top: 16.0.h),
            child: Text.rich(
              TextSpan(
                text: 'New to NaborGo? ',
                style: TextStyle(
                  fontSize: 12.0.spMin,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF374151),
                ),
                children: <InlineSpan>[
                  ClickableTextSpan(
                    onTap: () => notifier.onSignUp(context, false),
                    text: 'Create an account',
                    style: TextStyle(
                      fontSize: 12.0.spMin,
                      fontWeight: FontWeight.w700,
                      color: epicBlue,
                    ),
                  ),
                  const TextSpan(text: '  ·  '),
                  ClickableTextSpan(
                    onTap: () => notifier.onSignUp(context, true),
                    text: 'Continue as a guest',
                    style: TextStyle(
                      fontSize: 12.0.spMin,
                      fontWeight: FontWeight.w700,
                      color: epicBlue,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}
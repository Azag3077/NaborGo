import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import 'provider.dart';

class SelectSignupType extends ConsumerWidget {
  const SelectSignupType({super.key});

  static const routeName = 'select-auth-method';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(selectSignupTypeProvider);
    final notifier = ref.read(selectSignupTypeProvider.notifier);
    final role = ModalRoute.of(context)!.settings.arguments as Role;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Create new account'),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 32.0.h),
          child: Column(
            children: <Widget>[
              Text(
                'Fill your information below or register with your social account',
                textAlign: TextAlign.center,
                style: Work4MeTextStyle.body2Medium.copyWith(
                  color: const Color(0xFF66636A),
                ),
              ),
              SizedBox(height: 20.h),
              if (Platform.isIOS)
                SocialButton(
                  text: 'Continue with Apple',
                  isLoading: state.appleIsLoading,
                  icon: ImageAssetNames.apple,
                  onPressed: () => notifier.handleSignIn(
                    context,
                    AuthType.apple,
                    role,
                  ),
                ),
              SocialButton(
                text: 'Continue with Facebook',
                icon: ImageAssetNames.facebook,
                isLoading: state.facebookIsLoading,
                onPressed: () => notifier.handleSignIn(
                  context,
                  AuthType.facebook,
                  role,
                ),
              ),
              SocialButton(
                text: 'Continue with Google',
                icon: ImageAssetNames.google,
                isLoading: state.googleIsLoading,
                onPressed: () => notifier.handleSignIn(
                  context,
                  AuthType.google,
                  role,
                ),
              ),
              8.0.verticalSpace,
              const Text('Or'),
              20.0.verticalSpace,
              CustomFilledButton(
                text: 'Continue with email',
                onPressed: () => notifier.handleSignIn(
                  context,
                  AuthType.email,
                  role,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => notifier.onSkip(context, role),
                child: Text(
                  'Go to Home Screen',
                  style: TextStyle(color: epicBlue),
                ),
              ),
              const Spacer(),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.0.w),
                child: Text(
                  'By using NaborGo, you agree to the Terms and Privacy Policy.',
                  style: Work4MeTextStyle.caption1Regular,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

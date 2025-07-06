import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import 'provider.dart';

class SelectSignupType extends ConsumerWidget {
  const SelectSignupType({super.key});

  static const routeName = 'select-auth-method';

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
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(selectSignupTypeProvider);
    final notifier = ref.read(selectSignupTypeProvider.notifier);
    final role = ModalRoute.of(context)!.settings.arguments as Role;

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text('Create new account'),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 32.0.h),
        child: Column(
          children: <Widget>[
            Text(
              'Fill your information below or '
              'register with your social account',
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
              margin: EdgeInsets.zero,
              onPressed: () => notifier.handleSignIn(
                context,
                AuthType.google,
                role,
              ),
            ),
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
            CustomFilledButton(
              text: 'Continue with email',
              onPressed: () => notifier.handleSignIn(
                context,
                AuthType.email,
                role,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

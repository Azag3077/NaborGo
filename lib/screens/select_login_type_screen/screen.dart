import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import '../select-auth-method/components/button.dart';
import 'providers.dart';

class SelectLoginTypeScreen extends ConsumerWidget {
  const SelectLoginTypeScreen({super.key});

  static const routeName = 'select-login-type';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(selectLoginTypeScreenProvider);

    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: const Text(Work4MeText.loginTitle),
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          children: <Widget>[
            12.0.verticalSpace,
            Text(
              Work4MeText.loginSubtitle,
              textAlign: TextAlign.center,
              style: Work4MeTextStyle.body2Medium.copyWith(
                color: const Color(0xFF66636A),
              ),
            ),
            24.0.verticalSpace,
            CustomFilledButton(
              text: 'Continue with email',
              onPressed: () => notifier.onContinueWithEmail(context),
            ),
            20.0.verticalSpace,
            const Text('Or'),
            20.0.verticalSpace,
            if (Platform.isIOS)
              SocialButton(
                text: 'Continue with Apple',
                icon: ImageAssetNames.apple,
                onPressed: () =>
                    notifier.handleSocialSignIn(context, SignInProvider.apple),
              ),
            SocialButton(
              text: 'Continue with Facebook',
              icon: ImageAssetNames.facebook,
              onPressed: () {},
              // onPressed: () => notifier.handleSocialSignIn(
              //     context, SignInProvider.facebook),
            ),
            SocialButton(
              text: 'Continue with Google',
              icon: ImageAssetNames.google,
              onPressed: () {},
              // onPressed: () =>
              //     notifier.handleSocialSignIn(context, SignInProvider.google),
            ),
            const Spacer(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.0.w),
              child: Text(
                'By using Work For Me, you agree to the Terms and Privacy Policy.',
                style: Work4MeTextStyle.caption1Regular,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

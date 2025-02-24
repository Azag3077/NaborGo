import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import '../../data/network/api_services/firebase.dart';
import '../../routers/app_routes.dart';

class SelectAuthMethodScreen extends ConsumerWidget {
  const SelectAuthMethodScreen({super.key});

  static const routeName = 'select-auth-method';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ModalRoute.of(context)!.settings.arguments as Role;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Create new account'),
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withValues(alpha: .4),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 10.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              'Fill your information below or register with your social account',
              style: Work4MeTextStyle.body2Medium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            CustomButton(
              text: 'Continue with email',
              onPressed: () => pushNamed(
                  context, AppRoutes.registration.routeName,
                  arguments: role),
            ),
            SizedBox(height: 10.h),
            SocialButton(
              text: 'Continue with Apple',
              icon: ImageAssetNames.apple,
              onPressed: () => _handleSocialSignIn(ref, SignInProvider.apple),
            ),
            SocialButton(
              text: 'Continue with Facebook',
              icon: ImageAssetNames.facebook,
              onPressed: () =>
                  _handleSocialSignIn(ref, SignInProvider.facebook),
            ),
            SocialButton(
              text: 'Continue with Google',
              icon: ImageAssetNames.google,
              onPressed: () => _handleSocialSignIn(ref, SignInProvider.google),
            ),
            const Spacer(),
            TextButton(
              onPressed: () =>
                  pushNamed(context, AppRoutes.navigation.routeName),
              child: const Text('Go to Home Screen'),
            ),
            Text(
              'By using Work For Me, you agree to the Terms and Privacy Policy.',
              style: Work4MeTextStyle.caption1Regular,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton(String text, String asset, VoidCallback onPressed) {
    return MaterialButton(
      onPressed: onPressed,
      padding: EdgeInsets.symmetric(vertical: 12.h),
      color: Colors.white,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0.r)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(asset, height: 24.h),
          SizedBox(width: 10.w),
          Text(text, style: Work4MeTextStyle.body2Medium),
        ],
      ),
    );
  }

  void _handleSocialSignIn(WidgetRef ref, SignInProvider provider) async {
    final authService = FirebaseAuthService();
    String? token;

    switch (provider) {
      case SignInProvider.google:
        token = await authService.signInWithGoogle();
        break;
      case SignInProvider.facebook:
        token = await authService.signInWithFacebook();
        break;
      case SignInProvider.apple:
        token = await authService.signInWithApple();
        break;
    }

    /* if (token != null) {
      final response = await http.post(
    } */
  }
}

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final String icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed,
      padding: EdgeInsets.symmetric(
        horizontal: 16.0.w,
        vertical: 14.0.h,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0.r),
        side: BorderSide(
          width: 1.6.w,
          color: textFormFieldBorderColor,
        ),
      ),
      child: Row(
        children: <Widget>[
          Image.asset(icon),
          Expanded(
            child: Text(
              text,
              style: Work4MeTextStyle.body2Regular,
            ),
          )
          // else if (hintText != null)
          //   Expanded(
          //     child: Text(
          //       hintText!,
          //       style: Work4MeTextStyle.body2Regular
          //           .copyWith(color: textFieldBorderColor),
          //     ),
          //   ),
        ],
      ),
    );
  }
}

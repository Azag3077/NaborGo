import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/network/api_services/firebase.dart';
import '../../routers/app_routes.dart';
import '../../components/buttons.dart';
import '../../data/enums.dart';

class SelectAuthMethodScreen extends ConsumerWidget {
  const SelectAuthMethodScreen({super.key});

  static const routeName = 'select-auth-method';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ModalRoute.of(context)!.settings.arguments as Role;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 24.0.w,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Text(
          "Create new account",
          style: Work4MeTextStyle.h6SemiBold,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 10.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(
              "Fill your information below or register with your social account",
              style: Work4MeTextStyle.body2Medium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            CustomButton(
                text: "Continue with email",
                onPressed: () => pushNamed(
                    context, AppRoutes.registration.routeName,
                    arguments: role)),
            SizedBox(height: 10.h),
            _buildSocialButton("Continue with Apple", "apple_logo.png",
                () => _handleSocialSignIn(ref, SignInProvider.apple)),
            _buildSocialButton("Continue with Facebook", "facebook_logo.png",
                () => _handleSocialSignIn(ref, SignInProvider.facebook)),
            _buildSocialButton("Continue with Google", "google_logo.png",
                () => _handleSocialSignIn(ref, SignInProvider.google)),
            Spacer(),
            TextButton(
              onPressed: () =>
                  pushNamed(context, AppRoutes.navigation.routeName),
              child: Text("Go to Home Screen"),
            ),
            Text(
              "By using Work For Me, you agree to the Terms and Privacy Policy.",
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
          Image.asset("assets/$asset", height: 24.h),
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

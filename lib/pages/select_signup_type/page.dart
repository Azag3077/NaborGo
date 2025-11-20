import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../data/enums.dart';
import 'provider.dart';

class SelectSignupType extends ConsumerWidget {
  const SelectSignupType({super.key});

  static const String routeName = 'select-auth-method';

  // —————————————————————————————————————————————————————————————
  // Local UI bits (match Login styling)
  // —————————————————————————————————————————————————————————————

  Widget _orDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.0.h),
      child: Row(
        children: <Widget>[
          Expanded(child: Container(height: 1.0.h, color: const Color(0xFFE6E8EB))),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.0.w),
            child: Text(
              'or',
              style: TextStyle(
                fontSize: 12.0.spMin,
                color: const Color(0xFF6E7187),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(child: Container(height: 1.0.h, color: const Color(0xFFE6E8EB))),
        ],
      ),
    );
  }

  Widget _socialRowButton({
    required String text,
    required String asset,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.0.h),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(12.0.r),
        child: Container(
          height: 48.0.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.0.r),
            border: Border.all(color: const Color(0xFFE2E5E9)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 14.0.w),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  asset,
                  width: 20.0.w,
                  height: 20.0.w,
                  fit: BoxFit.contain,
                ),
              ),
              Center(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(selectSignupTypeProvider);
    final notifier =
        ref.read(selectSignupTypeProvider.notifier);
    final Role role = ModalRoute.of(context)!.settings.arguments as Role;

    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        title: const Text('Create new account'),
        shadowColor: Colors.black.withValues(alpha: .4),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 16.0.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(bottom: 12.0.h),
                child: Text(
                  'Join NaborGo in seconds — sign up with Google, Facebook, or your email.',
                  textAlign: TextAlign.center,
                  style: Work4MeTextStyle.body2Medium.copyWith(
                    color: const Color(0xFF66636A),
                  ),
                ),
              ),

              // Social rows — Google, Facebook, Apple (iOS)
              _socialRowButton(
                text: 'Continue with Google',
                asset: ImageAssetNames.google,
                isLoading: state.googleIsLoading,
                onTap: () => notifier.handleSignIn(context, AuthType.google, role),
              ),
              _socialRowButton(
                text: 'Continue with Facebook',
                asset: ImageAssetNames.facebook, // old/neutral icon (no blue fill)
                isLoading: state.facebookIsLoading,
                onTap: () => notifier.handleSignIn(context, AuthType.facebook, role),
              ),
              if (Platform.isIOS)
                _socialRowButton(
                  text: 'Continue with Apple',
                  asset: ImageAssetNames.apple,
                  isLoading: state.appleIsLoading,
                  onTap: () => notifier.handleSignIn(context, AuthType.apple, role),
                ),

              _orDivider(),

              // Email fallback
              SizedBox(
                height: 48.0.h,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      notifier.handleSignIn(context, AuthType.email, role),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: epicBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0.r),
                    ),
                  ),
                  child: Text(
                    'Continue with email',
                    style: TextStyle(
                      fontSize: 15.0.spMin,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .2,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Login option
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Log in',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: epicBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      // Keep separate component; reduce font size in that file like we did on Login
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

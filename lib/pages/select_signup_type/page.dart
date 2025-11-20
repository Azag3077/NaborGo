import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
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
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(14.0.r),
          child: Container(
            height: 56.0.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.0.r),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.5.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.0.w),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Image.asset(
                      asset,
                      width: 20.0.w,
                      height: 20.0.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Center(
                  child: isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(epicBlue),
                          ),
                        )
                      : Text(
                          text,
                          style: TextStyle(
                            fontSize: 15.0.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1F2937),
                            letterSpacing: 0.2,
                          ),
                        ),
                ),
              ],
            ),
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
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: Colors.white,
        shadowColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: const Color(0xFF1F2937),
            size: 24.sp,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 16.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header section
              Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1F2937),
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Join NaborGo in seconds — sign up with your preferred method.',
                style: TextStyle(
                  fontSize: 15.sp,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 32.h),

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
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14.0.r),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF066DD1).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 56.0.h,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () =>
                        notifier.handleSignIn(context, AuthType.email, role),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.0.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 20.sp,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Continue with email',
                          style: TextStyle(
                            fontSize: 16.0.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24.h),

              // Login option
              Container(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: const Color(0xFFE5E7EB),
                    width: 1.w,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18.sp,
                      color: const Color(0xFF6B7280),
                    ),
                    SizedBox(width: 8.w),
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
                        padding: EdgeInsets.zero,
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

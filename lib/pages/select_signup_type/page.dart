import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/text.dart';
import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../data/enums.dart';
import '../login/provider.dart';
import 'provider.dart';

class SelectSignupType extends ConsumerWidget {
  const SelectSignupType({super.key});

  static const String routeName = 'select-auth-method';

  // —————————————————————————————————————————————————————————————
  // Local UI bits (match Login styling)
  // —————————————————————————————————————————————————————————————

  Widget _orDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.0.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 1.5.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFFE5E7EB),
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.0.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: const Color(0xFFE5E7EB),
                width: 1.w,
              ),
            ),
            child: Text(
              'OR',
              style: TextStyle(
                fontSize: 12.0.sp,
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 1.5.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFE5E7EB),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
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
    // Clear pending Firebase signup when user navigates to regular signup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pendingFirebaseSignupProvider.notifier).state = null;
    });

    final state = ref.watch(selectSignupTypeProvider);
    final notifier = ref.read(selectSignupTypeProvider.notifier);
    final Role role = ModalRoute.of(context)!.settings.arguments as Role;

    return Scaffold(
      backgroundColor: Colors.white,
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
          padding: EdgeInsets.symmetric(horizontal: 24.0.w, vertical: 4.0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Header section with icon
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF066DD1).withOpacity(0.1),
                          const Color(0xFF0EA5E9).withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Icon(
                      Icons.person_add_rounded,
                      size: 28.sp,
                      color: const Color(0xFF066DD1),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      'Create Account',
                      style: TextStyle(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1F2937),
                        letterSpacing: -0.8,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'Join thousands of users on NaborGo. Choose your preferred sign-up method below.',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 28.h),

              // Social rows — Google, Facebook, Apple (iOS)
              _socialRowButton(
                text: 'Continue with Google',
                asset: ImageAssetNames.google,
                isLoading: state.googleIsLoading,
                onTap: () =>
                    notifier.handleSignIn(context, AuthType.google, role),
              ),
              _socialRowButton(
                text: 'Continue with Facebook',
                asset:
                    ImageAssetNames.facebook, // old/neutral icon (no blue fill)
                isLoading: state.facebookIsLoading,
                onTap: () =>
                    notifier.handleSignIn(context, AuthType.facebook, role),
              ),
              if (Platform.isIOS)
                _socialRowButton(
                  text: 'Continue with Apple',
                  asset: ImageAssetNames.apple,
                  isLoading: state.appleIsLoading,
                  onTap: () =>
                      notifier.handleSignIn(context, AuthType.apple, role),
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
              InkWell(
                onTap: () {
                  Navigator.of(context).pop(); // Pop select-signup-type
                  Navigator.of(context)
                      .pop(); // Pop select-user-type if present
                },
                borderRadius: BorderRadius.circular(16.r),
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF066DD1).withOpacity(0.05),
                        const Color(0xFF0EA5E9).withOpacity(0.02),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: const Color(0xFF066DD1).withOpacity(0.15),
                      width: 1.5.w,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF066DD1).withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.login_rounded,
                          size: 18.sp,
                          color: const Color(0xFF066DD1),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'Already have an account? ',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFF6B7280),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Log in',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFF066DD1),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
      // Keep separate component; reduce font size in that file like we did on Login
      bottomNavigationBar: const PrivacyPolicyText(),
    );
  }
}

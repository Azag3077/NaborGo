import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/app_buttons.dart';
import '../../constants/color_constants.dart';
import 'provider.dart';

class UnAuthenticatedPage extends ConsumerWidget {
  const UnAuthenticatedPage(
      this.action, {
        super.key,
        this.shouldPop = false,
        this.padding,
      });

  final String action;
  final bool shouldPop;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(unAuthenticatedPageProvider);

    return Padding(
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: 48.0.w,
            vertical: 32.0.h,
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Icon(
            Icons.lock,
            size: 104.0.sp,
            color: epicBlue,
          )
              .animate()
              .fade(duration: 600.ms)
              .scale(duration: 600.ms, curve: Curves.elasticOut),
          12.0.verticalSpace,
          Text(
            'Please sign-up or login to $action',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20.0.sp,
              color: const Color(0xFF3B3D3A),
              fontWeight: FontWeight.w800,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.5, duration: 500.ms),
          16.0.verticalSpace,
          AppButton.filled(
            text: 'Sign Up',
            onPressed: () => notifier.onSignUp(context, shouldPop),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.5, duration: 500.ms),
          8.0.verticalSpace,
          TextButton(
            onPressed: () => notifier.onSignIn(context, shouldPop),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Text(
                  'Already have an account?',
                  style: TextStyle(color: Colors.black),
                ),
                SizedBox(width: 4.0.w),
                Text(
                  'Sign in',
                  style: TextStyle(
                    color: epicBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideY(begin: 0.5, duration: 500.ms),
          ),
          if (padding == null) 104.0.verticalSpace,
        ],
      ),
    );
  }
}

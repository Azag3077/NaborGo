import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import r'package:top_snackbar_flutter/top_snack_bar.dart';

import '../constants/color_constants.dart';
import '../main.dart';

enum SnackBarType { info, success, error }

// Track if a snackbar is currently showing to prevent overlaps
bool _isSnackBarShowing = false;

void showSnackBar(
  String message, [
  SnackBarType type = SnackBarType.info,
]) {
  // Don't show a new snackbar if one is already showing
  if (_isSnackBarShowing) return;

  final overlay = navigatorKey.currentState?.overlay;

  if (overlay == null || !overlay.mounted) return;

  _isSnackBarShowing = true;

  // Add haptic feedback for success and error
  if (type == SnackBarType.success) {
    HapticFeedback.lightImpact();
  } else if (type == SnackBarType.error) {
    HapticFeedback.mediumImpact();
  }

  late final Widget child;

  switch (type) {
    case SnackBarType.info:
      child = _NaborgoSnackBar(
        message: message,
        icon: Icons.info_rounded,
        backgroundColor: epicBlue,
        iconBackgroundColor: tileIconBgColor,
        gradientColors: [const Color(0xFF066DD1), const Color(0xFF0B5AB8)],
      );
    case SnackBarType.success:
      child = _NaborgoSnackBar(
        message: message,
        icon: Icons.check_circle_rounded,
        backgroundColor: greenColor,
        iconBackgroundColor: greenColorPrimary,
        gradientColors: [const Color(0xFF1AAE6F), const Color(0xFF15955D)],
      );
    case SnackBarType.error:
      child = _NaborgoSnackBar(
        message: message,
        icon: Icons.error_rounded,
        backgroundColor: pryRed,
        iconBackgroundColor: secRed,
        gradientColors: [const Color(0xFFEF4444), const Color(0xFFDC2626)],
      );
  }

  // Calculate duration based on message length
  final wordCount = message.split(' ').length;
  final duration = Duration(
    milliseconds: 2000 + (wordCount * 200).clamp(0, 2000),
  );

  showTopSnackBar(
    overlay,
    child,
    snackBarPosition: SnackBarPosition.bottom,
    dismissType: DismissType.onSwipe,
    displayDuration: duration,
    animationDuration: const Duration(milliseconds: 400),
    reverseAnimationDuration: const Duration(milliseconds: 300),
    padding: EdgeInsets.only(
      left: 16.w,
      right: 16.w,
      bottom: 90.h, // Add bottom padding to avoid overlaying bottom buttons
    ),
    onDismissed: () {
      _isSnackBarShowing = false;
    },
  );
}

class _NaborgoSnackBar extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color backgroundColor;
  final Color iconBackgroundColor;
  final List<Color> gradientColors;

  const _NaborgoSnackBar({
    required this.message,
    required this.icon,
    required this.backgroundColor,
    required this.iconBackgroundColor,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h, top: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: backgroundColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: [
                    BoxShadow(
                      color: backgroundColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 24.r,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: black2,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showCustomTopSnackBar({
  required String title,
  required String body,
  SnackBarType type = SnackBarType.info,
  VoidCallback? onTap,
}) {
  final overlay = navigatorKey.currentState?.overlay;
  if (overlay == null || !overlay.mounted) return;

  showTopSnackBar(
    overlay,
    _NaborgoNotificationSnackBar(
      title: title,
      body: body,
      onTap: onTap,
    ),
    snackBarPosition: SnackBarPosition.top,
    dismissType: DismissType.onSwipe,
    displayDuration: const Duration(seconds: 4),
  );
}

class _NaborgoNotificationSnackBar extends StatelessWidget {
  final String title;
  final String body;
  final VoidCallback? onTap;

  const _NaborgoNotificationSnackBar({
    required this.title,
    required this.body,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: epicBlue.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(14.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.notifications_outlined,
                  color: epicBlue,
                  size: 22.r,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: black2,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: body2Regular,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                SizedBox(width: 8.w),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(8.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: epicBlueSecondary,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'View',
                        style: TextStyle(
                          color: epicBlue,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

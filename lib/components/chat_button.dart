import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';

/// A gradient-styled chat button following Naborgo brand guidelines
class ChatButton extends StatelessWidget {
  const ChatButton({
    super.key,
    required this.username,
    required this.onPressed,
    this.isFullWidth = true,
  });

  final String username;
  final VoidCallback onPressed;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        gradient: LinearGradient(
          colors: [epicBlue, const Color(0xFF0B5AB8)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: epicBlue.withValues(alpha: 0.25),
            offset: Offset(0, 3.h),
            blurRadius: 8.r,
          ),
        ],
      ),
      width: isFullWidth ? double.infinity : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: 14.h,
              horizontal: isFullWidth ? 0 : 24.w,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Chat with $username',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.spMin,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

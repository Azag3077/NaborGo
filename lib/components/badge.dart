import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomBadge extends StatelessWidget {
  const CustomBadge({
    super.key,
    this.count,
    this.child,
  });

  final int? count;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final shouldShow = count != null && count! > 0;
    final displayText = shouldShow ? (count! > 99 ? '99+' : '$count') : '';
    
    return Badge(
      label: !shouldShow
          ? null
          : Container(
              constraints: BoxConstraints(
                minWidth: 18.w,
                minHeight: 18.w,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: Colors.white,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  displayText,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                    height: 1.0,
                  ),
                ),
              ),
            ),
      padding: EdgeInsets.symmetric(
        horizontal: displayText.length > 2 ? 5.w : 4.w,
        vertical: 3.h,
      ),
      backgroundColor: Colors.transparent,
      offset: Offset(6.w, -6.h),
      isLabelVisible: shouldShow,
      child: child,
    );
  }
}

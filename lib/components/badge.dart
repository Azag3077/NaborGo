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
    return Badge(
      label: count == null || count! <= 0
          ? null
          : Text(count! > 99 ? '99+' : '$count'),
      textStyle: TextStyle(
        color: Colors.white,
        fontSize: 10.0.spMin,
        fontWeight: FontWeight.bold,
      ),
      padding: EdgeInsets.all(4.0.w),
      backgroundColor: Colors.red.shade600,
      isLabelVisible: count != null && (count ?? 0) > 0,
      child: child,
    );
  }
}

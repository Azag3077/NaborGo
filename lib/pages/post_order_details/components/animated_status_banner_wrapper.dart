import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../order_details/regular/components/banner.dart';

class AnimatedStatusBannerWrapper extends StatelessWidget {
  const AnimatedStatusBannerWrapper({
    super.key,
    required this.icon,
    required this.color,
    required this.body,
    this.action,
    this.bgColor,
    this.borderColor,
    this.padding,
    this.margin,
    this.crossAxisAlignment = CrossAxisAlignment.end,
    this.dividerBelow = true,
    this.animate = true,
  });

  /// Main icon in the banner (e.g., info, warning, error)
  final IconData icon;

  /// Color of the icon and possibly text
  final Color color;

  /// Optional custom background color, overrides default faded color
  final Color? bgColor;

  /// Optional border color
  final Color? borderColor;

  /// Main body of the banner (typically Text.rich or Text)
  final Widget body;

  /// Optional call-to-action button (e.g., "Chat", "View Dispute")
  final Widget? action;

  /// Custom padding (defaults to internal vertical + horizontal)
  final EdgeInsetsGeometry? padding;

  /// Custom margin (defaults to vertical spacing)
  final EdgeInsetsGeometry? margin;

  /// Controls alignment of banner content
  final CrossAxisAlignment crossAxisAlignment;

  /// Whether to include a Divider below the banner
  final bool dividerBelow;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: padding ??
          EdgeInsets.symmetric(
            vertical: 8.0.h,
            horizontal: 12.0.w,
          ),
      margin: margin ?? EdgeInsets.symmetric(vertical: 6.0.h),
      decoration: BoxDecoration(
        color: bgColor ?? color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(8.0.r),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Column(
        spacing: 8.0.h,
        crossAxisAlignment: crossAxisAlignment,
        children: <Widget>[
          2.0.verticalSpace,
          Row(
            spacing: 8.0.w,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                icon,
                size: 30.0.sp,
                color: color,
              ),
              Expanded(
                child: DefaultTextStyle(
                  style: TextStyle(
                    fontSize: 14.0.spMin,
                    color: Colors.black.withValues(alpha: .7),
                    fontWeight: FontWeight.w500,
                  ),
                  child: body,
                ),
              ),
            ],
          ),
          if (action != null) action!,
        ],
      ),
    );

    return Column(
      children: <Widget>[
        AnimatedAlertBanner(
          borderRadius: BorderRadius.circular(8.0.r),
          child: content,
        ),
        if (dividerBelow)
          Divider(height: 14.0.h).animate(delay: 200.ms).fade(duration: 600.ms),
      ],
    );
  }
}
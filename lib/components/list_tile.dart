import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';

class CustomListTile extends StatelessWidget {
  const CustomListTile({
    super.key,
    required this.onTap,
    this.leading,
    this.leadingIconData,
    this.leadingSvgIconPath,
    this.leadingPngIconPath,
    required this.titleText,
    this.trailing,
    this.textColor,
    this.contentPadding,
    this.showLeading = true,
  });

  final VoidCallback onTap;
  final IconData? leadingIconData;
  final String? leadingSvgIconPath;
  final String? leadingPngIconPath;
  final Widget? leading;
  final Widget? trailing;
  final Color? textColor;
  final String titleText;
  final bool showLeading;
  final EdgeInsets? contentPadding;

  Widget get _buildLeading {
    late final Widget child;

    if (leadingIconData != null) {
      child = Icon(
        leadingIconData!,
        color: textColor ?? tileIconColor,
        size: 22.0.sp,
      );
    } else if (leadingSvgIconPath != null) {
      child = SvgPicture.asset(
        leadingSvgIconPath!,
        height: 22.0.sp,
        width: 22.0.sp,
      );
    } else {
      child = Image.asset(
        leadingPngIconPath!,
        height: 22.0.sp,
        width: 22.0.sp,
      );
    }

    return child;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.0.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.0.r),
          child: Container(
            padding: contentPadding ??
                EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 12.0.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0.r),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                if (leading != null || showLeading) ...[
                  if (leading != null)
                    leading!
                  else
                    Container(
                      padding: EdgeInsets.all(8.0.sp),
                      decoration: BoxDecoration(
                        color: (textColor ?? epicBlue).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8.0.r),
                      ),
                      child: _buildLeading,
                    ),
                  SizedBox(width: 14.0.w),
                ],
                Expanded(
                  child: Text(
                    titleText,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      fontSize: 15.0.spMin,
                      color: textColor ?? blackText,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                SizedBox(width: 8.0.w),
                trailing ??
                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.grey.shade400,
                      size: 16.0.sp,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

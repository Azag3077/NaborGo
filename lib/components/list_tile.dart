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
      );
    } else if (leadingSvgIconPath != null) {
      child = SvgPicture.asset(
        leadingSvgIconPath!,
        height: 24.w,
        width: 24.w,
      );
    } else {
      child = Image.asset(
        leadingPngIconPath!,
        height: 24.w,
        width: 24.w,
      );
    }

    return child;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.0.h),
      child: ListTile(
        onTap: onTap,
        leading: leading ?? (showLeading ? _buildLeading : null),
        horizontalTitleGap: 18.0.w,
        title: Text(
          titleText,
          style: Work4MeTextStyle.caption1Regular.copyWith(
            fontSize: 16.0.spMin,
            color: textColor ?? blackText,
            fontWeight: FontWeight.w500,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0.r),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        trailing: trailing ??
            Icon(
              Icons.chevron_right,
              color: mithrilColor,
            ),
        visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
        contentPadding:
            contentPadding ?? EdgeInsets.symmetric(horizontal: 12.0.w),
      ),
    );
  }
}

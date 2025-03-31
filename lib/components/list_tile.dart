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
    this.contentPadding,
  });

  final VoidCallback onTap;
  final IconData? leadingIconData;
  final String? leadingSvgIconPath;
  final String? leadingPngIconPath;
  final Widget? leading;
  final Widget? trailing;
  final String titleText;
  final EdgeInsets? contentPadding;

  Widget get _buildLeading {
    late final Widget child;

    if (leadingIconData != null) {
      child = Icon(
        leadingIconData!,
        color: tileIconColor,
      );
    } else if (leadingSvgIconPath != null) {
      child = SvgPicture.asset(leadingSvgIconPath!);
    } else {
      child = Image.asset(
        leadingPngIconPath!,
        height: 20.h,
        width: 20.w,
      );
    }

    return Container(
      height: 44.h,
      width: 44.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tileIconBgColor,
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: leading ?? _buildLeading,
      title: Text(
        titleText,
        style: Work4MeTextStyle.caption1Regular.copyWith(
          fontSize: 16.0.sp,
          color: blackText,
          fontWeight: FontWeight.w500,
        ),
      ),
      tileColor: tileColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0.r),
      ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right,
            color: mithrilColor,
          ),
      contentPadding: contentPadding ??
          EdgeInsets.symmetric(
            horizontal: 12.0.w,
            vertical: 4.0.h,
          ),
    );
  }
}

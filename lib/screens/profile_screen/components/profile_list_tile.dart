import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class ProfileListTile extends StatelessWidget {
  const ProfileListTile({
    super.key,
    required this.onTap,
    this.leadingIconPath,
    this.leadingIconData,
    required this.titleText,
    this.trailing,
    this.contentPadding,
  });
  final VoidCallback onTap;
  final String? leadingIconPath;
  final IconData? leadingIconData;
  final Widget? trailing;
  final String titleText;
  final EdgeInsets? contentPadding;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        height: 44.h,
        width: 44.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: iconButtonBgColor,
        ),
        child: leadingIconPath != null
            ? Image.asset(
                leadingIconPath!,
                height: 20.h,
                width: 20.w,
              )
            : Icon(
                leadingIconData,
                color: mithrilColor,
              ),
      ),
      title: Text(
        titleText,
        style: Work4MeTextStyle.caption1Regular.copyWith(
            fontSize: 17.sp, color: blackText, fontWeight: FontWeight.w400),
      ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right,
            color: mithrilColor,
          ),
      contentPadding: contentPadding ??
          EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 4.0.h,
          ),
    );
  }
}

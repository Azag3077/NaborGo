import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class IconWidget extends StatelessWidget {
  const IconWidget({
    super.key,
    required this.icon,
    required this.textPath,
    required this.onTap,
  });

  final IconData? icon;
  final String textPath;
  final void Function()? onTap;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          height: 44.h,
          width: 44.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: epicBlueSecondary,
          ),
          child: Center(child: Icon(icon, color: mithrilColor,),),
        ),
        SizedBox(width: 15.w),
        Text(textPath, style: Work4MeTextStyle.caption1Regular.copyWith(fontSize: 17.sp, color: blackText, fontWeight: FontWeight.w400),),
        const Spacer(),
        GestureDetector(onTap: onTap, child: Icon(Icons.chevron_right, color: mithrilColor,),),
      ],
    );
  }
}

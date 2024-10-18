import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/text_style_constants.dart';
import '../constants/color_constants.dart';
import '../routers/router.dart';
import 'buttons.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.onArrowBack,
    this.onSkip,
    this.actions,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onArrowBack;
  final VoidCallback? onSkip;
  final List<Widget>? actions;

  @override
  Size get preferredSize => Size.fromHeight(108.0.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      titleSpacing: 10.0.w,
      centerTitle: false,
      automaticallyImplyLeading: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              IconButton(
                onPressed: onArrowBack ?? () => pop(context),
                icon: const Icon(Icons.arrow_back),
              ),
              if (actions != null) ...actions!,
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: 16.0.w, right: 8.0.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        title,
                        style: Work4MeTextStyle.h6Medium,
                      ),
                    ),
                    if (onSkip != null)
                      FilledButton(
                        onPressed: onSkip,
                        child: Text(
                          'Skip',
                          style: TextStyle(fontSize: 12.0.sp),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: epicBlue.withOpacity(.08),
                          foregroundColor: epicBlue,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.0.w,
                            vertical: 4.0.h,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4.0.h),
                Text(
                  subtitle,
                  style: Work4MeTextStyle.caption1Regular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

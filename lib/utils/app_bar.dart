import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/text_style_constants.dart';
import '../routers/router.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    required this.subtitle,
  });
  final String title;
  final String subtitle;

  @override
  Size get preferredSize => Size.fromHeight(108.0.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 108.0.h,
      titleSpacing: 10.0.w,
      centerTitle: false,
      automaticallyImplyLeading: false,
      foregroundColor: Colors.white,
      backgroundColor: Theme.of(context).primaryColor,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          IconButton(
            onPressed: () => pop(context),
            icon: const Icon(Icons.arrow_back),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: Work4MeTextStyle.h6Medium.copyWith(
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.0.h),
                Text(
                  subtitle,
                  style: Work4MeTextStyle.caption1Regular.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

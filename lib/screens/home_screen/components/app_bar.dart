import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../chat/components/profile_image.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.onBellIcon,
    this.firstname,
    this.imageUrl,
    this.extraChildren = const [],
    this.toolbarHeight,
    this.onProfileImage,
    this.onProfileName,
    this.onProfile,
  });

  final double? toolbarHeight;
  final String? firstname;
  final String? imageUrl;
  final List<Widget> extraChildren;
  final VoidCallback? onProfileImage;
  final VoidCallback? onProfileName;
  final VoidCallback onBellIcon;
  final VoidCallback? onProfile;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      //elevation: 4,
      //shadowColor: Colors.black12,
      surfaceTintColor: Colors.transparent,
      /* shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(16.0),
        ),
      ), */
      title: GestureDetector(
        onTap: onProfile,
        child: Row(
          spacing: 6.0.w,
          children: <Widget>[
            ProfileImage(
              imageUrl: imageUrl,
              dimension: 40.0.w,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    spacing: 4.0.w,
                    children: <Widget>[
                      Text(
                        'Hey,',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 16.0.sp,
                        ),
                      ),
                      Text(
                        firstname ?? 'User',
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 16.0.sp,
                          color: epicBlue,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'What service do you need?',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 16.0.sp,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        IconButton(
          onPressed: onBellIcon,
          icon: SvgPicture.asset(Work4MeSvgAssets.bell),
          style: IconButton.styleFrom(
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        8.0.horizontalSpace,
      ],
      bottom: PreferredSize(
        preferredSize: Size.zero,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w),
          child: Column(
            children: extraChildren,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../chat/components/profile_image.dart';

class CustomerHomeAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const CustomerHomeAppBar({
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
            Hero(
              tag: 'UserProfileImageFromHomeToAccountPage',
              child: ProfileImage(
                imageUrl: imageUrl,
                dimension: 40.0.w,
              ),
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
                        style: Work4MeTextStyle.homeHeader,
                      ),
                      Text(
                        firstname ?? 'User',
                        style: Work4MeTextStyle.homeHeader
                            .copyWith(color: epicBlue),
                      ),
                    ],
                  ),
                  Text(
                    'What service do you need?',
                    style: Work4MeTextStyle.homeHeader,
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

class VendorHomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VendorHomeAppBar({
    super.key,
    required this.onBellIcon,
    required this.firstname,
    this.imageUrl,
    this.extraChildren = const [],
    this.toolbarHeight,
    this.onProfileImage,
    this.onProfileName,
    this.onProfile,
  });

  final double? toolbarHeight;
  final String firstname;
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
      surfaceTintColor: Colors.transparent,
      backgroundColor: epicBlue,
      centerTitle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(6.0.r),
        ),
      ),
      title: GestureDetector(
        onTap: onProfile,
        child: Column(
          spacing: 4.0.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Hey, $firstname!',
              style: Work4MeTextStyle.homeHeader.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20.0.spMin,
              ),
            ),
            Text(
              'Explore available jobs',
              style: Work4MeTextStyle.homeHeader.copyWith(
                color: Colors.white,
                fontSize: 16.0.spMin,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        GestureDetector(
          onTap: onProfile,
          child: Hero(
            tag: 'UserProfileImageFromHomeToAccountPage',
            child: ProfileImage(
              imageUrl: imageUrl,
              dimension: 40.0.w,
            ),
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

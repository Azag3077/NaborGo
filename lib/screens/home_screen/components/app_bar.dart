import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../chat/components/profile_image.dart';

/// A rounded, colored customer header with greeting and a search area that
/// visually sits on the same background.
class CustomerHomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomerHomeAppBar({
    super.key,
    required this.onBellIcon,
    this.firstname,
    this.imageUrl,
    this.extraChildren = const <Widget>[],
    this.toolbarHeight,
    this.onProfile,
    this.onProfileName,
    this.notificationCount = 0,
  });

  final double? toolbarHeight;
  final String? firstname;
  final String? imageUrl;
  final List<Widget> extraChildren;
  final VoidCallback? onProfile;
  final VoidCallback? onProfileName;
  final VoidCallback onBellIcon;
  final int notificationCount;

  @override
  Size get preferredSize =>
      Size.fromHeight((toolbarHeight ?? kToolbarHeight) + 40.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: sectionColor,
      elevation: 0,
      centerTitle: false,
      toolbarHeight: toolbarHeight ?? 92.0.h,
      surfaceTintColor: Colors.transparent,

      title: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onProfile,
        child: Row(
          spacing: 10.0.w,
          children: <Widget>[
            Hero(
              tag: 'UserProfileImageFromHomeToAccountPage',
              child: ProfileImage(
                imageUrl: imageUrl,
                  dimension: 40.0.w,
                  onTap: onProfile,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    spacing: 6.0.w,
                    children: <Widget>[
                      Text(
                        'Hi',
                        style: Work4MeTextStyle.homeHeader.copyWith(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      GestureDetector(
                        onTap: onProfileName,
                        child: Text(
                          (firstname?.isNotEmpty ?? false) ? firstname! : 'User',
                          style: Work4MeTextStyle.homeHeader.copyWith(
                            color: epicBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text('👋', style: TextStyle(fontSize: 16.0.spMin)),
                      //Text('👋🏽', style: TextStyle(fontSize: 16.0.spMin)),
                    ],
                  ),
                  Text(
                    'What service do you need?',
                    style: Work4MeTextStyle.homeHeader.copyWith(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                      fontSize: 14.0.spMin,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.only(right: 8.0.w),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              IconButton(
                onPressed: onBellIcon,
                icon: SvgPicture.asset(
                  Work4MeSvgAssets.bell,
                  colorFilter: const ColorFilter.mode(
                    Colors.black87,
                    BlendMode.srcIn,
                  ),
                ),
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 2.w,
                  top: 2.h,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Text(
                      notificationCount > 99 ? '99+' : '$notificationCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],

      bottom: PreferredSize(
        preferredSize: Size.fromHeight(64.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 8.0.h),
          child: Column(
            children: extraChildren.map((child) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ],
                ),
                child: child,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class VendorHomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VendorHomeAppBar({
    super.key,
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
  final VoidCallback? onProfile;

  @override
  Size get preferredSize =>
      Size.fromHeight((toolbarHeight ?? kToolbarHeight) + (extraChildren.isEmpty ? 0 : 60.h));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              epicBlue,
              const Color(0xFF0557B8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.0.r)),
          boxShadow: [
            BoxShadow(
              color: epicBlue.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Greeting
                  Text(
                    "Welcome back, $firstname! 👋",
                    style: Work4MeTextStyle.homeHeader.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 20.0.spMin,
                      letterSpacing: -0.5,
                    ),
                  ),
                  6.0.verticalSpace,
                  // Subtitle
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.business_center_rounded,
                          size: 14.sp,
                          color: Colors.white,
                        ),
                        6.0.horizontalSpace,
                        Text(
                          "Ready to serve",
                          style: Work4MeTextStyle.homeHeader.copyWith(
                            color: Colors.white,
                            fontSize: 13.0.spMin,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onProfileImage ?? onProfile,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Hero(
                  tag: 'UserProfileImageFromHomeToAccountPage',
                  child: ProfileImage(
                    imageUrl: imageUrl,
                    dimension: 48.0.w,
                    onTap: onProfileImage ?? onProfile,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(extraChildren.isEmpty ? 0 : 60.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
          child: Column(
            children: extraChildren.map((child) {
              return Container(
                margin: EdgeInsets.only(bottom: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    )
                  ],
                ),
                child: child,
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
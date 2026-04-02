import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../utils/providers.dart';
import '../../chat/components/profile_image.dart';

/// A rounded, colored customer header with greeting and a search area that
/// visually sits on the same background.
class CustomerHomeAppBar extends ConsumerWidget implements PreferredSizeWidget {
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

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Size get preferredSize =>
      Size.fromHeight((toolbarHeight ?? kToolbarHeight) + 40.h);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnreadAsync = ref.watch(hasUnreadNotificationsProvider);
    final hasUnread = hasUnreadAsync.valueOrNull ?? false;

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
                          (firstname?.isNotEmpty ?? false)
                              ? firstname!
                              : 'User',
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
              Container(
                decoration: hasUnread
                    ? BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            epicBlue.withOpacity(0.12),
                            epicBlue.withOpacity(0.06),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      )
                    : null,
                child: IconButton(
                  onPressed: onBellIcon,
                  icon: SvgPicture.asset(
                    Work4MeSvgAssets.bell,
                    colorFilter: ColorFilter.mode(
                      hasUnread ? epicBlue : Colors.black87,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              if (hasUnread)
                Positioned(
                  right: 8.w,
                  top: 8.h,
                  child: Container(
                    width: 10.w,
                    height: 10.h,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.red.shade400,
                          Colors.red.shade600,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.4),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              if (notificationCount > 0)
                Positioned(
                  right: 2.w,
                  top: 2.h,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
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

class VendorHomeAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const VendorHomeAppBar({
    super.key,
    required this.firstname,
    this.imageUrl,
    this.extraChildren = const [],
    this.toolbarHeight,
    this.onProfileImage,
    this.onProfileName,
    this.onProfile,
    this.onBellIcon,
    this.isActive = true,
    this.notificationCount = 0,
  });

  final double? toolbarHeight;
  final String firstname;
  final String? imageUrl;
  final List<Widget> extraChildren;
  final VoidCallback? onProfileImage;
  final VoidCallback? onProfileName;
  final VoidCallback? onProfile;
  final VoidCallback? onBellIcon;
  final bool isActive;
  final int notificationCount;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Size get preferredSize => Size.fromHeight((toolbarHeight ?? kToolbarHeight) +
      4.h +
      (extraChildren.isEmpty ? 0 : 60.h));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasUnreadAsync = ref.watch(hasUnreadNotificationsProvider);
    final hasUnread = hasUnreadAsync.valueOrNull ?? false;

    return AppBar(
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      toolbarHeight: toolbarHeight,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              epicBlue,
              const Color(0xFF0445A0),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20.0.r)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
      ),
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  8.0.verticalSpace,
                  // Greeting
                  Text(
                    '$_greeting, $firstname! 👋',
                    style: Work4MeTextStyle.homeHeader.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 21.0.spMin,
                      letterSpacing: -0.3,
                      height: 1,
                    ),
                  ),
                  10.0.verticalSpace,
                  // Availability badge
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF10B981).withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: isActive
                            ? const Color(0xFF10B981).withValues(alpha: 0.4)
                            : Colors.white.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7.w,
                          height: 7.w,
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF10B981)
                                : const Color(0xFFEF4444),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (isActive
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFEF4444))
                                    .withValues(alpha: 0.5),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        6.0.horizontalSpace,
                        Text(
                          isActive ? 'Available' : 'Not Available',
                          style: Work4MeTextStyle.homeHeader.copyWith(
                            color: Colors.white,
                            fontSize: 12.0.spMin,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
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
      actions: onBellIcon != null
          ? <Widget>[
              Padding(
                padding: EdgeInsets.only(right: 16.0.w),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      decoration: hasUnread
                          ? BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.25),
                                  Colors.white.withOpacity(0.15),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            )
                          : null,
                      child: IconButton(
                        onPressed: onBellIcon,
                        icon: SvgPicture.asset(
                          Work4MeSvgAssets.bell,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    if (hasUnread)
                      Positioned(
                        right: 8.w,
                        top: 8.h,
                        child: Container(
                          width: 10.w,
                          height: 10.h,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.red.shade400,
                                Colors.red.shade600,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.4),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 2.w,
                        top: 2.h,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(color: Colors.white, width: 1.2),
                          ),
                          child: Text(
                            notificationCount > 99
                                ? '99+'
                                : '$notificationCount',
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
            ]
          : null,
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

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../components/place_holders.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.profileImageUrl,
    required this.profileName,
    required this.onBellIcon,
    this.extraChildren = const [],
    this.toolbarHeight,
    this.onProfileImage,
    this.onProfileName,
  });

  final String profileImageUrl;
  final String profileName;
  final double? toolbarHeight;
  final List<Widget> extraChildren;
  final VoidCallback? onProfileImage;
  final VoidCallback? onProfileName;
  final VoidCallback onBellIcon;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);

  String get _profileImageUrl =>
      profileImageUrl.isEmpty ? Work4MeAssetsPath.profileImg : profileImageUrl;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      surfaceTintColor: Colors.transparent,
      title: Column(
        children: <Widget>[
          SizedBox(height: 8.0.h),
          Row(
            children: <Widget>[
              GestureDetector(
                onTap: onProfileImage,
                child: ImageLoader(
                  _profileImageUrl,
                  width: 40.0.w,
                  height: 40.0.w,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.grey.shade300,
                        spreadRadius: 1.0,
                        blurRadius: 2.0,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.0.w),
              Expanded(
                child: GestureDetector(
                  onTap: onProfileName,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        Work4MeText.homeWelcome,
                        style: Work4MeTextStyle.caption1Regular,
                      ),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              profileName,
                              style: Work4MeTextStyle.h6SemiBold
                                  .copyWith(fontSize: 18.sp),
                            ),
                          ),
                          SizedBox(width: 8.0.w),
                          Icon(
                            Icons.star,
                            size: 20.0.sp,
                            color: Colors.amber,
                          ),
                          SizedBox(width: 2.0.w),
                          Text(
                            '5.0',
                            style: TextStyle(fontSize: 14.0.sp),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onBellIcon,
                icon: SvgPicture.asset(Work4MeSvgAssets.bell),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          ...extraChildren,
        ],
      ),
    );
  }
}

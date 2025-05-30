import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({
    super.key,
    required this.onBellIcon,
    this.firstname,
    this.extraChildren = const [],
    this.toolbarHeight,
    this.onProfileImage,
    this.onProfileName,
    this.onFirstname,
  });

  final double? toolbarHeight;
  final String? firstname;
  final List<Widget> extraChildren;
  final VoidCallback? onProfileImage;
  final VoidCallback? onProfileName;
  final VoidCallback onBellIcon;
  final VoidCallback? onFirstname;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shadowColor: Colors.black12,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(16.0),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  spacing: 4.0.w,
                  children: <Widget>[
                    Image.asset(ImageAssetNames.location),
                    Text(
                      'Your Location',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16.0.sp,
                      ),
                    ),
                  ],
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
          if (firstname != null)
            GestureDetector(
              onTap: onFirstname,
              child: Text.rich(
                TextSpan(
                  text: 'Hey, ',
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 16.0.sp,
                  ),
                  children: <InlineSpan>[
                    TextSpan(
                      text: '$firstname!',
                      style: TextStyle(color: epicBlue),
                    ),
                    const TextSpan(text: ' What service do you need?'),
                  ],
                ),
              ),
            ),
          ...extraChildren,
        ],
      ),
    );
  }
}

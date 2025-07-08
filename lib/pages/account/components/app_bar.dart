import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class ProfileAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ProfileAppBar({
    super.key,
    required this.profileImageUrl,
    required this.profileName,
    this.onProfileImage,
    this.onProfileName,
  });

  final String profileImageUrl;
  final String profileName;
  final VoidCallback? onProfileImage;
  final VoidCallback? onProfileName;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  String get _profileImageUrl =>
      profileImageUrl.isEmpty ? Work4MeAssetsPath.profileImg : profileImageUrl;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: preferredSize.height,
      surfaceTintColor: Colors.transparent,
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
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
            SizedBox(width: 10.0.w),
            Text(
              profileName,
              style: Work4MeTextStyle.caption1Regular.copyWith(
                fontSize: 16.spMin,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.verified,
              color: epicBlue,
            ),
          ],
        ),
      ),
    );
  }
}

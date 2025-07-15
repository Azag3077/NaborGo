import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../screens/media_display/page.dart';

class UserProfileImage extends StatelessWidget {
  const UserProfileImage({
    super.key,
    required this.imageUrl,
    this.isLoading = false,
    required this.onUpdate,
    this.onRemove,
    this.dimension,
  });

  final String imageUrl;
  final double? dimension;
  final bool isLoading;
  final ValueChanged<int> onUpdate;
  final VoidCallback? onRemove;

  double get _dimension => dimension ?? 88.0.w;

  PopupMenuItem _buildPopupMenuItem({
    required VoidCallback? onTap,
    required IconData icon,
    required String text,
    bool enabled = true,
    Color? color,
  }) {
    return PopupMenuItem(
      enabled: enabled,
      onTap: onTap,
      child: Row(
        spacing: 8.0.w,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 20.0.sp,
            color: color ?? Colors.blueGrey,
          ),
          Text(
            text,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  void _onView(BuildContext context) {
    if (imageUrl.isEmpty) return;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.transparent,
        pageBuilder: (context, animation, secondaryAnimation) {
          return PhotoPreviewPage(
            imageUrls: [imageUrl],
            initialIndex: 0,
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
        reverseTransitionDuration: const Duration(milliseconds: 300),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: <Widget>[
        GestureDetector(
          onTap: () => _onView(context),
          child: Hero(
            tag: 'UserProfileImageFromHomeToAccountPage',
            child: ProfileImage(
              imageUrl: imageUrl,
              dimension: _dimension,
            ),
          ),
        ),

        /// Loading spinner
        if (isLoading)
          Positioned.fill(
            child: CircularProgressIndicator(
              color: epicBlue,
              strokeWidth: 2.5.w,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              strokeCap: StrokeCap.round,
            ),
          ),

        /// The pen icon button
        Container(
          padding: EdgeInsets.all(2.5.w),
          decoration: ShapeDecoration(
            shape: const CircleBorder(),
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: PopupMenuButton(
            icon: const Icon(Icons.edit),
            style: IconButton.styleFrom(
              backgroundColor: epicBlue,
              foregroundColor: Colors.white,
              iconSize: 18.0.sp,
              minimumSize: Size.zero,
              padding: EdgeInsets.all(6.0.sp),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            offset: Offset(10.0.w, 10.0.h),
            position: PopupMenuPosition.under,
            enabled: !isLoading,
            color: Colors.white,
            itemBuilder: (BuildContext context) {
              return <PopupMenuItem>[
                _buildPopupMenuItem(
                  enabled: imageUrl.isNotEmpty,
                  icon: CupertinoIcons.eye,
                  text: 'View profile image',
                  onTap: () => _onView(context),
                ),
                PopupMenuItem(
                  height: 24.0.h,
                  onTap: () {},
                  padding: EdgeInsets.zero,
                  child: ExpansionTile(
                    title: Row(
                      spacing: 8.0.w,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.person_add_alt,
                          color: Colors.blueGrey,
                          size: 20.0.sp,
                        ),
                        const Text('Update profile image'),
                        Icon(
                          Icons.arrow_right,
                          size: 20.0.sp,
                          color: Colors.blueGrey,
                        ),
                      ],
                    ),
                    shape: Border.symmetric(
                      horizontal: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                    tilePadding: EdgeInsets.only(left: 12.0.w),
                    minTileHeight: 24.0.h,
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    expandedAlignment: Alignment.centerLeft,
                    showTrailingIcon: false,
                    children: <Widget>[
                      _buildPopupMenuItem(
                        icon: CupertinoIcons.camera,
                        text: 'Take a picture',
                        onTap: () => onUpdate(0),
                      ),
                      _buildPopupMenuItem(
                        icon: CupertinoIcons.photo_on_rectangle,
                        text: 'Pick from gallery',
                        onTap: () => onUpdate(1),
                      ),
                    ],
                  ),
                ),
                _buildPopupMenuItem(
                  icon: Icons.person_remove_alt_1_outlined,
                  text: 'Remove profile image',
                  color: pryRed,
                  onTap: onRemove,
                ),
              ];
            },
          ),
        )
      ],
    );
  }
}

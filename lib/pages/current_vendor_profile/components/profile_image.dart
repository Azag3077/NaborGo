import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../routers/app_routes.dart';
import '../../../screens/chat/components/profile_image.dart';
import '../../../screens/image_viewer/page.dart';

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

  void _onView(BuildContext context) {
    if (imageUrl.isEmpty) return;
    navigateWithFade(context, PhotoPreviewPage(imageUrls: [imageUrl]));
  }

  void _showPhotoOptionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0.r)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.0.h, horizontal: 16.0.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Profile Picture',
                style: TextStyle(
                  fontSize: 18.0.spMin,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              16.0.verticalSpace,
              if (imageUrl.isNotEmpty) ...[
                _buildOptionTile(
                  context: context,
                  icon: CupertinoIcons.eye,
                  title: 'View profile picture',
                  onTap: () {
                    Navigator.pop(context);
                    _onView(context);
                  },
                ),
                12.0.verticalSpace,
              ],
              _buildOptionTile(
                context: context,
                icon: CupertinoIcons.camera,
                title: 'Take a photo',
                onTap: () {
                  Navigator.pop(context);
                  onUpdate(0);
                },
              ),
              12.0.verticalSpace,
              _buildOptionTile(
                context: context,
                icon: CupertinoIcons.photo_on_rectangle,
                title: 'Choose from gallery',
                onTap: () {
                  Navigator.pop(context);
                  onUpdate(1);
                },
              ),
              if (onRemove != null && imageUrl.isNotEmpty) ...[
                12.0.verticalSpace,
                _buildOptionTile(
                  context: context,
                  icon: Icons.delete_outline,
                  title: 'Remove profile picture',
                  color: pryRed,
                  onTap: () {
                    Navigator.pop(context);
                    onRemove!();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
  }) {
    final effectiveColor = color ?? Colors.black87;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 14.0.h, horizontal: 16.0.w),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.0.sp),
              decoration: BoxDecoration(
                color: (color ?? epicBlue).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 22.0.sp,
                color: effectiveColor,
              ),
            ),
            16.0.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15.0.spMin,
                  fontWeight: FontWeight.w600,
                  color: effectiveColor,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.0.sp,
              color: Colors.grey.shade400,
            ),
          ],
        ),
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
          child: IconButton(
            onPressed: isLoading ? null : () => _showPhotoOptionsSheet(context),
            icon: const Icon(Icons.edit),
            style: IconButton.styleFrom(
              backgroundColor: epicBlue,
              foregroundColor: Colors.white,
              iconSize: 18.0.sp,
              minimumSize: Size.zero,
              padding: EdgeInsets.all(6.0.sp),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        )
      ],
    );
  }
}

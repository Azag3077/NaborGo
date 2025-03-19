import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';

class UserProfileImage extends StatelessWidget {
  const UserProfileImage({
    super.key,
    required this.imageUrl,
    this.onTap,
    this.onEdit,
    this.dimension,
  });

  final String imageUrl;
  final double? dimension;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  double get _dimension => dimension ?? 88.0.w;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: <Widget>[
        GestureDetector(
          onTap: onTap,
          child: ImageLoader(
            imageUrl,
            width: _dimension,
            height: _dimension,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(_dimension / 2),
            ),
          ),
        ),
        if (onEdit != null)
          IconButton(
            onPressed: onEdit,
            style: IconButton.styleFrom(
              backgroundColor: epicBlue,
              foregroundColor: Colors.white,
              iconSize: 20.0.sp,
              minimumSize: Size.zero,
              padding: EdgeInsets.all(6.0.sp),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.edit),
          ),
      ],
    );
  }
}

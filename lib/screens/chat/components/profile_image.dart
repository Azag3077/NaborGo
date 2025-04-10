import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/place_holders.dart';
import '../../../constants/color_constants.dart';

class ProfileImage extends StatelessWidget {
  const ProfileImage({
    super.key,
    this.imageUrl,
    this.isActive,
    this.dimension,
    this.onTap,
  });

  final String? imageUrl;
  final bool? isActive;
  final double? dimension;
  final VoidCallback? onTap;

  double get _dimension => dimension ?? 48.0.w;

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return SizedBox.square(
        dimension: _dimension,
        child: Container(
          padding: const EdgeInsets.all(4.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey.shade200,
          ),
          child: const FittedBox(
            fit: BoxFit.cover,
            child: Icon(
              Icons.person,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(_dimension / 2),
            child: ImageLoader(
              imageUrl!,
              width: _dimension,
              height: _dimension,
            ),
          ),
          if (isActive != null)
            Positioned(
              right: 1.w,
              bottom: 1.h,
              child: Container(
                padding: EdgeInsets.all(1.2.sp),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).scaffoldBackgroundColor,
                ),
                child: SizedBox.square(
                  dimension: 8.0.w,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive! ? activeColor : hintColor,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

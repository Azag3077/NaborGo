import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/image.dart';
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
    final Widget content;

    if (imageUrl == null || imageUrl!.isEmpty) {
      content = SizedBox.square(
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
    } else {
      content = Stack(
        children: <Widget>[
          ImageLoader1(
            imageUrl!,
            dimension: _dimension,
            rounded: true,
            fit: BoxFit.cover,
            onTap: onTap,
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
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: content,
    );
  }
}

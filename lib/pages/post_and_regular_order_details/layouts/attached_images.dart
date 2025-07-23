import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';
import '../../order_details/components/gallery.dart';
import '../components/title_text.dart';

class AttachedImagesLayout extends StatelessWidget {
  const AttachedImagesLayout({
    super.key,
    required this.imagesUrl,
    required this.toggleImageGridExpansion,
    required this.imageGridIsExpanded,
  });

  final List<String> imagesUrl;
  final VoidCallback toggleImageGridExpansion;
  final bool imageGridIsExpanded;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InkWell(
          onTap: toggleImageGridExpansion,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const TitleText('Attached Images'),
              IconButton(
                onPressed: toggleImageGridExpansion,
                style: IconButton.styleFrom(
                  backgroundColor: tileColor,
                  foregroundColor: epicBlue,
                  minimumSize: Size.zero,
                  iconSize: 20.0.sp,
                  padding: EdgeInsets.all(6.0.w),
                ),
                icon: AnimatedRotation(
                  turns: imageGridIsExpanded ? 0.0 : -.25,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(Icons.expand_more),
                ),
              )
            ],
          ),
        ),
        CustomAnimatedSwitcher(
          value: imageGridIsExpanded,
          child: Padding(
            padding: EdgeInsets.only(bottom: 12.0.h),
            child: ImageGallery(imagesUrl),
          ),
        ),
        Divider(height: 14.0.h),
        8.0.verticalSpace,
      ],
    );
  }
}

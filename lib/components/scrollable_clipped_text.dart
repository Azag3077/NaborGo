import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/asset_path.dart';
import '../constants/color_constants.dart';
import '../screens/chat/components/profile_image.dart';
import 'text.dart';

class ScrollableClippedText extends StatelessWidget {
  const ScrollableClippedText({
    super.key,
    required this.title,
    this.content,
    this.imageUrl,
    this.extra,
  });

  final String title;
  final String? content;
  final String? imageUrl;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.0.w,
        vertical: 4.0.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0.r),
        border: Border.all(color: textFieldBorderColor),
      ),
      constraints: BoxConstraints(maxHeight: 300.0.h),
      child: SingleChildScrollView(
        child: Row(
          spacing: 8.0.w,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(top: 4.0.h),
              child: Image.asset(ImageAssetNames.share),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.0.spMin,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (content != null)
                    ReadMoreText(
                      content!,
                      style: TextStyle(
                        fontSize: 14.0.spMin,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
            if (extra != null)
              extra!
            else
              ProfileImage(
                imageUrl: imageUrl,
                dimension: 40.0.w,
              ),
          ],
        ),
      ),
    );
  }
}

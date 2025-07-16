import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../constants/text_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/models/documents.dart';
import '../../../../pages/order_details/regular/components/banner.dart';

class AnnouncementContainer extends StatelessWidget {
  const AnnouncementContainer({
    super.key,
    this.doc,
    required this.onPressed,
  });

  final Document? doc;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedAlertBanner(
      borderRadius: BorderRadius.circular(12.0.r),
      child: MaterialButton(
        onPressed: onPressed,
        elevation: 0,
        highlightElevation: 0,
        color: announcementBGColor,
        padding: EdgeInsets.symmetric(
          horizontal: 12.0.w,
          vertical: 8.0.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    Work4MeText.announcement,
                    style: Work4MeTextStyle.body2SemiBold,
                  ),
                  Text(
                    Work4MeText.announcementSubText,
                    style: Work4MeTextStyle.caption2Regular,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.0.w),
            Container(
              padding: EdgeInsets.all(6.0.sp),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: epicBlue,
              ),
              child: Icon(
                Icons.arrow_forward,
                color: Colors.white,
                size: 20.0.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

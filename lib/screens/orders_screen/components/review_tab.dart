import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class ReviewTab extends StatelessWidget {
  const ReviewTab({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 32.h,
                width: 32.w,
                decoration: BoxDecoration(
                  color: epicBlue,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    Work4MeText.a,
                    style: Work4MeTextStyle.h6SemiBold.copyWith(
                        color: whiteText,
                        fontSize: 16.spMin,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SizedBox(width: 5.w),
              Text(
                Work4MeText.armenSargsyan,
                style: Work4MeTextStyle.h6SemiBold.copyWith(
                    color: blackText,
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              ...List.generate(
                5,
                (index) => Icon(
                  Icons.star,
                  size: 20.sp,
                  color: index < 4 ? starFillColor : mithrilColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            Work4MeText.reviewComment,
            style: Work4MeTextStyle.h6SemiBold.copyWith(
                color: mithrilColor,
                fontSize: 11.spMin,
                fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}

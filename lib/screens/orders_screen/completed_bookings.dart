import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/bookings_richtext.dart';

class CompletedOrdersWidget extends StatelessWidget {
  const CompletedOrdersWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20.sp,
        right: 20.sp,
        top: 20.sp,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: List.generate(
            5,
            (index) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: placeboBlueColor,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(10.sp),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Image.asset(
                              Work4MeAssetsPath.makeupArtist,
                              height: 92.h,
                              width: 92.w,
                            ),
                            SizedBox(
                              width: 10.w,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      Work4MeText.glitzMakeupStudio,
                                      style: Work4MeTextStyle.caption1Regular
                                          .copyWith(
                                              color: blackText,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 18.spMin),
                                    ),
                                    SizedBox(
                                      width: 10.w,
                                    ),
                                    Container(
                                      height: 20.h,
                                      width: 20.w,
                                      decoration: BoxDecoration(
                                        color: greenColor,
                                        borderRadius:
                                            BorderRadius.circular(6.r),
                                      ),
                                      child: Icon(
                                        Icons.done_outlined,
                                        size: 14.sp,
                                        color: whiteText,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 20.h),
                                const DateAndTimeRichTextWidget(
                                    firstText: Work4MeText.dateAndTime,
                                    secondText: Work4MeText.dec24th),
                                SizedBox(
                                  height: 10.h,
                                ),
                                const LocationRichTextWidget(
                                    firstText: Work4MeText.location,
                                    secondText: Work4MeText.lekki),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';

class CancelledOrdersWidget extends StatelessWidget {
  const CancelledOrdersWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
      child: Column(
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
                                  color: salmonRedColor,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Icon(
                                  Icons.close_outlined,
                                  size: 14.sp,
                                  color: whiteText,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: Work4MeText.dateAndTime,
                                  style: Work4MeTextStyle.caption1Regular
                                      .copyWith(
                                          color: caption1Regular,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13.spMin),
                                ),
                                TextSpan(
                                  text: Work4MeText.dec24th,
                                  style: Work4MeTextStyle.caption1Regular
                                      .copyWith(
                                          color: blackText,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.spMin),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 10.h,
                          ),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: Work4MeText.location,
                                  style: Work4MeTextStyle.caption1Regular
                                      .copyWith(
                                          color: caption1Regular,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 13.spMin),
                                ),
                                TextSpan(
                                  text: Work4MeText.lekki,
                                  style: Work4MeTextStyle.caption1Regular
                                      .copyWith(
                                          color: blackText,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.spMin),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

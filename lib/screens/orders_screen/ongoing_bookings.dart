import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';
import 'components/bookings_button.dart';
import 'components/bookings_richtext.dart';

class OngoingOrdersWidget extends StatelessWidget {
  const OngoingOrdersWidget({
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
            // height: 188.h,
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
                                    color: epicBlue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.expand_less_outlined,
                                    size: 18.sp,
                                    color: whiteText,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            const DateAndTimeRichTextWidget(
                              firstText: Work4MeText.dateAndTime,
                              secondText: Work4MeText.dec24th,
                            ),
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

                    SizedBox(height: 20.h),

                    //////////////////////////////////////////////////////////
                    /// CANCEL AND COMPLETE BUTTONS
                    //////////////////////////////////////////////////////////
                    Row(
                      children: [
                        Expanded(
                          child: OrdersFilledButton(
                            text: Work4MeText.cancel,
                            backgroundColor: selfidWhiteColor,
                            side: BorderSide(color: selfidWhiteColor),
                            color: salmonRedColor,
                            fontSize: 18.spMin,
                            onPressed: () {},
                          ),
                        ),
                        SizedBox(width: 15.0.sp),
                        Expanded(
                          child: OrdersOutlinedButton(
                            text: Work4MeText.complete,
                            onPressed: () {
                              pushNamed(
                                  context, AppRoutes.makePayment.routeName);
                            },
                          ),
                        ),
                      ],
                    ),
                  ]),
            ),
          ),
          SizedBox(height: 20.h),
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
                                  color: epicBlue,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.expand_more_outlined,
                                  size: 18.sp,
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
        ],
      ),
    );
  }
}

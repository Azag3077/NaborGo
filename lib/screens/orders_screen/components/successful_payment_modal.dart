import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text_fields.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../routers/app_routes.dart';
import 'bookings_button.dart';

class SuccessfulPaymentModalSheet extends StatefulWidget {
  const SuccessfulPaymentModalSheet({
    super.key,
  });

  @override
  State<SuccessfulPaymentModalSheet> createState() =>
      _SuccessfulPaymentModalSheetState();
}

class _SuccessfulPaymentModalSheetState
    extends State<SuccessfulPaymentModalSheet> {
  final reviewController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 506.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: whiteText,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 56.h,
                width: 56.w,
                decoration: BoxDecoration(
                  color: peacefulRainColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    height: 32.h,
                    width: 32.w,
                    decoration: BoxDecoration(
                      color: deepGreenColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.done, color: whiteText, size: 20.sp),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 20.h,
            ),
            Center(
              child: Text(
                Work4MeText.paymentSuccessful,
                style: Work4MeTextStyle.h6SemiBold.copyWith(
                    color: blackText,
                    fontSize: 24.spMin,
                    fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10.h),
            Center(
              child: Text(
                Work4MeText.order,
                style: Work4MeTextStyle.caption1Regular.copyWith(
                    color: mithrilColor,
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w400),
              ),
            ),

            SizedBox(height: 20.sp),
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
              ],
            ),
            SizedBox(height: 20.h),
            Text(
              Work4MeText.score,
              style: Work4MeTextStyle.caption1Regular.copyWith(
                  color: mithrilColor,
                  fontSize: 18.spMin,
                  fontWeight: FontWeight.w400),
            ),
            SizedBox(height: 5.sp),

            //////////////////////////////////////////////////////////
            /// STAR RATING
            //////////////////////////////////////////////////////////
            Row(
              children: List.generate(
                5,
                (index) => Row(
                  children: [
                    Icon(
                      Icons.star,
                      size: 25.sp,
                      color: mithrilColor,
                    ),
                    if (index < 4) SizedBox(width: 15.sp),
                  ],
                ),
              ),
            ),

            SizedBox(
              height: 20.sp,
            ),

            //////////////////////////////////////////////////////////
            /// REVIEW FIELDS
            //////////////////////////////////////////////////////////
            CustomTextFormField(
              // hintText: Work4MeText.johnDoe,
              controller: reviewController,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              labelText: Work4MeText.review,
            ),
            SizedBox(height: 20.h),

            //////////////////////////////////////////////////////////
            /// LEAVE REVIEW BUTTON
            /////////////////////////////////////////////////////////
            OrdersFilledButton(
              text: Work4MeText.leaveReview,
              backgroundColor: epicBlue,
              side: BorderSide(color: epicBlue),
              color: whiteText,
              fontSize: 18.spMin,
              onPressed: () {
                pushNamed(
                  context,
                  AppRoutes.orderDetailsPage.routeName,
                );
              },
            ),
            SizedBox(height: 10.sp),
            Center(
              child: TextButton(
                onPressed: () {},
                child: Text(
                  Work4MeText.onboardingSkip,
                  style: Work4MeTextStyle.caption1Regular
                      .copyWith(fontSize: 18.spMin, color: epicBlue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

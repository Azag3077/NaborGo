import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';
// import '../../../routers/app_routes.dart';
import 'bookings_button.dart';

class CancelBookingModalSheet extends StatelessWidget {
  const CancelBookingModalSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 209.h,
      width: double.infinity,
      // decoration: BoxDecoration(
      //   // color: whiteText,
      //   borderRadius: BorderRadius.only(
      //     topLeft: Radius.circular(30.r),
      //     topRight: Radius.circular(30.r),
      //   ),
      // ),
      child: Padding(
        padding: EdgeInsets.all(20.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 24.h,
              width: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: blackText, width: 2.w, style: BorderStyle.solid),
              ),
              child: Icon(
                Icons.close,
                color: blackText,
              ),
            ),

            SizedBox(height: 20.sp),

            Text(
              Work4MeText.cancelBooking,
              style: Work4MeTextStyle.caption1Regular.copyWith(
                color: blackText,
                fontSize: 24.sp,
              ),
            ),

            SizedBox(
              height: 40.sp,
            ),

            //////////////////////////////////////////////////////////
            /// NO AND CANCEL BOOKING BUTTONS
            //////////////////////////////////////////////////////////
            Row(
              children: [
                Expanded(
                  child: BookingsOutlinedButton(
                    text: Work4MeText.no,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
                SizedBox(width: 15.sp),
                Expanded(
                  child: BookingsFilledButton(
                    text: Work4MeText.cancelBookingII,
                    backgroundColor: salmonRedColor,
                    side: BorderSide(color: salmonRedColor),
                    color: whiteText,
                    fontSize: 15.sp,
                    onPressed: () {
                      // pushNamed(context, AppRoutes.cancelledBookings.routeName);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

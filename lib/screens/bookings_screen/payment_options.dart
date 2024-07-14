import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';

class PaymentOptionsScreen extends StatefulWidget {
  const PaymentOptionsScreen({super.key});

  @override
  State<PaymentOptionsScreen> createState() => _PaymentOptionsScreenState();
}

class _PaymentOptionsScreenState extends State<PaymentOptionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: true,
        title: Text(
          Work4MeText.makePayment,
          style: Work4MeTextStyle.caption1Regular.copyWith(
              color: blackText, fontSize: 18.sp, fontWeight: FontWeight.w500),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////////
              /// PAYMENT OPTIONS INFO
              /////////////////////////////////////////////////////////
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Work4MeText.walletBalance, style: Work4MeTextStyle.h6SemiBold.copyWith(fontSize: 14.sp, color: mithrilColor),),
                      Text(Work4MeText.balance, style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText, fontWeight: FontWeight.w500),),
                    ],
                  ),
                  Container(
                    height: 40.h,
                    width: 136.w,
                    decoration: BoxDecoration(
                      color: epicBlueSecondary,
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(Work4MeText.addFunds, style: Work4MeTextStyle.caption1Regular.copyWith(color: epicBlue),),
                        SizedBox(width: 10.w),
                        Container(
                          height: 16.h,
                          width: 16.w,
                          decoration: BoxDecoration(
                            color: epicBlue,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Icon(Icons.add, color: whiteText, size: 12.sp,),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 50.h),
              Text(
                Work4MeText.pricingBreakdown,
                style: Work4MeTextStyle.h6SemiBold
                    .copyWith(color: blackText, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 20.h),
              //////////////////////////////////////////////////////////
              /// CONFIRM PRICE BUTTON
              /////////////////////////////////////////////////////////
              // CustomFilledButton(
              // //   text: Work4MeText.confirmPrice,
              // //   onPressed: () {},
              // // ),
            ],
          ),
        ),
      ),
    );
  }
}

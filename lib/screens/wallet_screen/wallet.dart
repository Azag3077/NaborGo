import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';
import 'components/inflow.dart';
import 'components/outflow.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Work4MeText.wallet,
          style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText),
        ),
        // leadingWidth: 50.w,
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////////
              /// WALLET BALANCE
              /////////////////////////////////////////////////////////
              Center(
                child: Text(
                  Work4MeText.walletBalance,
                  style: Work4MeTextStyle.h6SemiBold
                      .copyWith(fontSize: 12.spMin, color: caption1Regular),
                ),
              ),
              SizedBox(height: 10.h),
              Center(
                child: Text(
                  Work4MeText.balance,
                  style: Work4MeTextStyle.h6SemiBold
                      .copyWith(color: blackText, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 20.h),
              Container(
                height: 42.h,
                width: 335.w,
                decoration: BoxDecoration(
                  color: epicBlueSecondary,
                  borderRadius: BorderRadius.circular(25.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      Work4MeText.addFunds,
                      style: Work4MeTextStyle.caption1Regular
                          .copyWith(color: epicBlue),
                    ),
                    SizedBox(width: 10.w),
                    Container(
                      height: 16.h,
                      width: 16.w,
                      decoration: BoxDecoration(
                        color: epicBlue,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Icon(
                        Icons.add,
                        color: whiteText,
                        size: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              //////////////////////////////////////////////////////////
              /// TRANSACTION HISTORY
              /////////////////////////////////////////////////////////
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Work4MeText.transactionHistory,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                        color: blackText,
                        fontSize: 16.spMin,
                        fontWeight: FontWeight.w500),
                  ),
                  GestureDetector(
                    onTap: () {
                      pushNamed(context,
                          AppRoutes.walletTransactionHistory.routeName);
                    },
                    child: Text(
                      Work4MeText.seeAll,
                      style: Work4MeTextStyle.caption1Regular
                          .copyWith(color: epicBlue),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              //************* INFLOW ******************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //*************** OUTFLOW  *************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW  **************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //************* OUTFLOW **************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW **************/
              const InflowWidget(),
              SizedBox(height: 20.h),
              //************* OUTFLOW **************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* OUTFLOW **************/
              const OutflowWidget(),
              SizedBox(height: 20.h),
              //************* INFLOW **************/
              const InflowWidget(),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}

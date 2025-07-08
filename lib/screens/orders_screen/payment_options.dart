import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';
import 'components/add_new_card_modal.dart';
import 'components/bookings_button.dart';
import 'components/successful_payment_modal.dart';

class PaymentOptionsScreen extends StatefulWidget {
  const PaymentOptionsScreen({super.key});

  @override
  State<PaymentOptionsScreen> createState() => _PaymentOptionsScreenState();
}

class _PaymentOptionsScreenState extends State<PaymentOptionsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.paymentOptions)),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Work4MeText.walletBalance,
                        style: Work4MeTextStyle.h6SemiBold
                            .copyWith(fontSize: 14.spMin, color: mithrilColor),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        Work4MeText.balance,
                        style: Work4MeTextStyle.h6SemiBold.copyWith(
                            color: blackText,
                            fontSize: 30.spMin,
                            fontWeight: FontWeight.bold),
                      ),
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
                        Text(
                          Work4MeText.addFunds,
                          style: Work4MeTextStyle.caption1Regular.copyWith(
                              color: epicBlue,
                              fontSize: 16.spMin,
                              fontWeight: FontWeight.w500),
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
                ],
              ),
              SizedBox(height: 30.h),
              //////////////////////////////////////////////////////////
              /// PAY WITH WALLET
              /////////////////////////////////////////////////////////
              OrdersFilledButton(
                text: Work4MeText.payWithWallet,
                backgroundColor: epicBlue,
                side: BorderSide(color: epicBlue),
                color: whiteText,
                fontSize: 18.spMin,
                onPressed: () {
                  showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: whiteText,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(30.r),
                        ),
                      ),
                      builder: (BuildContext context) {
                        return const SuccessfulPaymentModalSheet();
                      });
                },
              ),
              SizedBox(height: 20.h),
              Text(
                Work4MeText.cards,
                style: Work4MeTextStyle.h6SemiBold.copyWith(
                    color: blackText,
                    fontWeight: FontWeight.w500,
                    fontSize: 18.spMin),
              ),
              SizedBox(height: 20.h),
              Container(
                height: 48.h,
                width: 336.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                      color: disabledBorderColor,
                      width: 2.w,
                      style: BorderStyle.solid),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Image.asset(Work4MeAssetsPath.mastercard),
                    Text(
                      Work4MeText.axisBank,
                      style: Work4MeTextStyle.h6SemiBold.copyWith(
                          color: mithrilColor,
                          fontWeight: FontWeight.w300,
                          fontSize: 14.spMin),
                    ),
                    const Icon(Icons.arrow_forward_ios),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                height: 48.h,
                width: 336.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                      color: disabledBorderColor,
                      width: 2.w,
                      style: BorderStyle.solid),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Image.asset(Work4MeAssetsPath.visa),
                    Text(
                      Work4MeText.hdfcBank,
                      style: Work4MeTextStyle.h6SemiBold.copyWith(
                          color: mithrilColor,
                          fontWeight: FontWeight.w300,
                          fontSize: 14.spMin),
                    ),
                    const Icon(Icons.arrow_forward_ios),
                  ],
                ),
              ),
              SizedBox(height: 30.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: whiteText,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30.r),
                            ),
                          ),
                          builder: (BuildContext context) {
                            return const AddNewCardModalSheet();
                          });
                    },
                    child: Container(
                      height: 20.h,
                      width: 24.w,
                      decoration: BoxDecoration(
                        color: veilingWaterfallsColor,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Icon(
                        Icons.add,
                        color: epicBlue,
                        size: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    Work4MeText.addNewCard,
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                        color: mithrilColor,
                        fontSize: 16.spMin,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Text(
                Work4MeText.otherPaymentOptions,
                style: Work4MeTextStyle.h6SemiBold.copyWith(
                    color: blackText,
                    fontWeight: FontWeight.w500,
                    fontSize: 18.spMin),
              ),
              SizedBox(height: 20.h),
              Container(
                height: 48.h,
                width: 336.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                      color: disabledBorderColor,
                      width: 2.w,
                      style: BorderStyle.solid),
                ),
                child: Padding(
                  padding: EdgeInsets.only(left: 10.sp, right: 10.sp),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Image.asset(Work4MeAssetsPath.bank),
                      SizedBox(width: 10.w),
                      Text(
                        Work4MeText.bankTransfer,
                        style: Work4MeTextStyle.h6SemiBold.copyWith(
                            color: mithrilColor,
                            fontWeight: FontWeight.w300,
                            fontSize: 16.spMin),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          pushNamed(context, AppRoutes.bankTransfer.routeName);
                        },
                        child: const Icon(Icons.arrow_forward_ios),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import 'components/bank_transfer_transaction_details.dart';
import 'components/bookings_button.dart';
import 'components/successful_payment_modal.dart';

class BankTransferScreen extends StatefulWidget {
  const BankTransferScreen({super.key});

  @override
  State<BankTransferScreen> createState() => _BankTransferScreenState();
}

class _BankTransferScreenState extends State<BankTransferScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.bankTransfer)),
      body: Padding(
        padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////////
              /// BANK TRANSFER INFO
              /////////////////////////////////////////////////////////
              Text(
                Work4MeText.completeTransaction,
                style: Work4MeTextStyle.h6SemiBold
                    .copyWith(color: blackText, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 10.h),
              Text(
                Work4MeText.proceed,
                style: Work4MeTextStyle.caption1Regular.copyWith(
                    color: mithrilColor,
                    fontWeight: FontWeight.w400,
                    fontSize: 18.spMin),
              ),
              SizedBox(height: 30.h),
              Container(
                // height: 144.h,
                width: 335.w,
                decoration: BoxDecoration(
                  color: placeboBlueColor,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.sp),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const BankTransferTransactionDetails(
                          leftText: Work4MeText.beneficiaryName,
                          rightText: Work4MeText.olusayo),
                      SizedBox(height: 20.h),
                      const BankTransferTransactionDetails(
                          leftText: Work4MeText.bank,
                          rightText: Work4MeText.zenith),
                      SizedBox(height: 20.h),
                      const BankTransferTransactionDetails(
                          leftText: Work4MeText.accountNumber,
                          rightText: Work4MeText.accountNumberDetails),
                      SizedBox(height: 20.h),
                      const BankTransferTransactionDetails(
                          leftText: Work4MeText.amount,
                          rightText: Work4MeText.transferAmount),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              Container(
                height: 52.h,
                width: 335.w,
                decoration: BoxDecoration(
                  color: springHeatColor,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Center(
                  child: SizedBox(
                    width: 300.w,
                    child: Text(
                      Work4MeText.accountInfo,
                      style: Work4MeTextStyle.caption1Regular.copyWith(
                          color: blackText,
                          fontSize: 12.spMin,
                          fontWeight: FontWeight.w400),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 160.h,
              ),
              //////////////////////////////////////////////////////////
              /// I HAVE MADE THIS TRANSFER BUTTON
              /////////////////////////////////////////////////////////
              OrdersFilledButton(
                text: Work4MeText.madeTransfer,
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
            ],
          ),
        ),
      ),
    );
  }
}

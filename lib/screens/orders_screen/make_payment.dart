// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../components/buttons.dart';
// import '../../components/text_fields.dart';
// import '../../constants/color_constants.dart';
// import '../../constants/text_constants.dart';
// import '../../constants/text_style_constants.dart';
// import '../../routers/app_routes.dart';
//
// class MakePaymentScreen extends StatefulWidget {
//   const MakePaymentScreen({super.key});
//
//   @override
//   State<MakePaymentScreen> createState() => _MakePaymentScreenState();
// }
//
// class _MakePaymentScreenState extends State<MakePaymentScreen> {
//   final serviceFeeController = TextEditingController();
//   final materialController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text(Work4MeText.makePayment)),
//       body: Padding(
//         padding: EdgeInsets.only(left: 20.sp, right: 20.sp, top: 20.sp),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               //////////////////////////////////////////////////////////
//               /// MAKE PAYMENT INFO
//               /////////////////////////////////////////////////////////
//               Container(
//                 height: 70.h,
//                 width: 335.w,
//                 decoration: BoxDecoration(
//                   color: springHeatColor,
//                   borderRadius: BorderRadius.circular(20.r),
//                 ),
//                 child: Center(
//                   child: SizedBox(
//                     width: 300.w,
//                     child: Text( Work4MeText.ensure, style: Work4MeTextStyle.caption1Regular.copyWith(color: crowsHeadColor, fontSize: 12.spMin, fontWeight: FontWeight.w300),textAlign: TextAlign.center,),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 20.h),
//               Container(
//                 // height: 52.h,
//                 width: 335.w,
//                 decoration: BoxDecoration(
//                   color: placeboBlueColor,
//                   borderRadius: BorderRadius.circular(20.r),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Text(Work4MeText.totalNegotiatedAmount, style: Work4MeTextStyle.h6SemiBold.copyWith(fontSize: 14.spMin, color: mithrilColor),),
//                     Text(Work4MeText.negotiatedAmount, style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText, fontWeight: FontWeight.w500),),
//                   ],
//                 ),
//               ),
//
//               SizedBox(height: 50.h),
//               Text( Work4MeText.pricingBreakdown, style: Work4MeTextStyle.h6SemiBold.copyWith(color: blackText, fontWeight: FontWeight.w500),),
//               SizedBox(height: 20.h),
//               CustomTextFormField(
//                 hintText: Work4MeText.serviceFeeAmount,
//                 controller: serviceFeeController,
//                 keyboardType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//                 textCapitalization: TextCapitalization.words,
//                 labelText: Work4MeText.serviceFee,
//               ),
//               CustomTextFormField(
//                 hintText: Work4MeText.materialOneAmount,
//                 controller: materialController,
//                 keyboardType: TextInputType.text,
//                 textInputAction: TextInputAction.next,
//                 textCapitalization: TextCapitalization.words,
//                 labelText: Work4MeText.materialOne,
//               ),
//               SizedBox(height: 150.h,),
//               //////////////////////////////////////////////////////////
//               /// CONFIRM PRICE BUTTON
//               /////////////////////////////////////////////////////////
//               CustomFilledButton(
//                 text: Work4MeText.confirmPrice,
//                 onPressed: () {
//                   pushNamed(context, AppRoutes.paymentOptions.routeName);
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../routers/app_routes.dart';

class MakePaymentScreen extends StatefulWidget {
  const MakePaymentScreen({super.key});

  @override
  State<MakePaymentScreen> createState() => _MakePaymentScreenState();
}

class _MakePaymentScreenState extends State<MakePaymentScreen> {
  final serviceFeeController = TextEditingController();
  final materialController = TextEditingController();

  @override
  void dispose() {
    serviceFeeController.dispose();
    materialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.completeOrder)),
      body: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.0.w,
                        vertical: 16.0.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20.0.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            Work4MeText.enterTotalNegotiatedAmount,
                            style: Work4MeTextStyle.caption2Medium,
                          ),
                          Text(
                            'N ---',
                            style: Work4MeTextStyle.h6SemiBold.copyWith(
                                color: blackText, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.0.h),
                    Text(
                      Work4MeText.pricingBreakdown,
                      style: Work4MeTextStyle.h6SemiBold,
                    ),
                    SizedBox(height: 24.0.h),
                    CustomTextFormField(
                      hintText: Work4MeText.serviceFeeAmount,
                      controller: serviceFeeController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      labelText: Work4MeText.serviceFee,
                    ),
                    CustomTextFormField(
                      hintText: Work4MeText.materialOneAmount,
                      controller: materialController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      labelText: Work4MeText.materialOne,
                    ),
                  ],
                ),
              ),
            ),
            CustomFilledButton(
              text: Work4MeText.confirmPrice,
              onPressed: () =>
                  pushNamed(context, AppRoutes.paymentOptions.routeName),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../components/buttons.dart';
import '../../components/text_fields.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/validators.dart';
import 'provider.dart';

class CompleteOrderScreen extends ConsumerWidget {
  const CompleteOrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalPrice = ref.watch(completeOrderNotifierProvider);
    final notifier = ref.read(completeOrderNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Work4MeText.completeOrder)),
      body: Padding(
        padding: EdgeInsets.all(24.0.sp),
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                child: Form(
                  key: notifier.formKey,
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
                              totalPrice,
                              style: Work4MeTextStyle.h6SemiBold.copyWith(
                                  color: blackText,
                                  fontWeight: FontWeight.w500),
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
                        controller: notifier.serviceFeeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        labelText: Work4MeText.serviceFee,
                        inputFormatters: [NumberInputFormatter()],
                        validator: Validator.amount,
                      ),
                      CustomTextFormField(
                        hintText: Work4MeText.materialOneAmount,
                        controller: notifier.materialController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        labelText: Work4MeText.materialOne,
                        inputFormatters: [NumberInputFormatter()],
                        validator: Validator.amount,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            CustomFilledButton(
              text: Work4MeText.confirmPrice,
              onPressed: () => notifier.onConfirmPrice(context),
            ),
          ],
        ),
      ),
    );
  }
}

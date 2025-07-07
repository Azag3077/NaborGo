import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/text_fields.dart';
import '../../../constants/text_constants.dart';

class PriceBreakdownTab extends StatefulWidget {
  const PriceBreakdownTab({
    super.key,
  });

  @override
  State<PriceBreakdownTab> createState() => _PriceBreakdownTabState();
}

class _PriceBreakdownTabState extends State<PriceBreakdownTab> {
  final serviceFeeController = TextEditingController();
  final materialController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 20.sp),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
    );
  }
}

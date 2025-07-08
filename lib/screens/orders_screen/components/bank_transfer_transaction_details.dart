import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class BankTransferTransactionDetails extends StatelessWidget {
  const BankTransferTransactionDetails({
    super.key,
    required this.leftText,
    required this.rightText,
  });

  final String leftText;
  final String rightText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          leftText,
          style: Work4MeTextStyle.caption1Regular
              .copyWith(fontSize: 14.spMin, color: mithrilColor),
        ),
        Text(
          rightText,
          style: Work4MeTextStyle.h6SemiBold
              .copyWith(fontSize: 13.spMin, color: blackText),
        ),
      ],
    );
  }
}

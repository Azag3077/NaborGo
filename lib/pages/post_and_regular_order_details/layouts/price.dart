import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';

class PriceLayout extends StatelessWidget {
  const PriceLayout(this.price, {super.key});

  final num? price;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Total cost',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 16.0.spMin,
                color: const Color(0xFF222222),
              ),
            ),
            CustomAnimatedSwitcher(
              value: price != null,
              axis: Axis.horizontal,
              placeholder: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 8.0.w,
                  vertical: 2.0.h,
                ),
                child: SizedBox.square(
                  dimension: 14.0.w,
                  child: CircularProgressIndicator(
                    color: epicBlue,
                    strokeWidth: 2.0.w,
                    strokeCap: StrokeCap.round,
                    backgroundColor: epicBlueSecondary,
                  ),
                ),
              ),
              child: Text(
                price?.toPrice() ?? '',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16.0.spMin,
                  color: const Color(0xFF222222),
                ),
              ),
            ),
          ],
        ),
        8.0.verticalSpace,
        const Divider(),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';

class PriceLayout extends StatelessWidget {
  const PriceLayout(this.price, {super.key});

  final num? price;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          margin: EdgeInsets.only(bottom: 8.0.h),
          padding: EdgeInsets.all(14.0.sp),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                epicBlue.withValues(alpha: 0.08),
                epicBlueSecondary.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12.0.r),
            border: Border.all(color: epicBlue.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6.0.sp),
                    decoration: BoxDecoration(
                      color: epicBlue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                    child: Icon(
                      Icons.payments_outlined,
                      size: 16.0.sp,
                      color: epicBlue,
                    ),
                  ),
                  10.0.horizontalSpace,
                  Text(
                    'Total Cost',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.0.spMin,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
              CustomAnimatedSwitcher(
                value: price != null,
                axis: Axis.horizontal,
                placeholder: SizedBox.square(
                  dimension: 16.0.w,
                  child: CircularProgressIndicator(
                    color: epicBlue,
                    strokeWidth: 2.0.w,
                    strokeCap: StrokeCap.round,
                    backgroundColor: epicBlueSecondary,
                  ),
                ),
                child: Text(
                  price?.toPrice() ?? '',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20.0.spMin,
                    color: epicBlue,
                    fontFamily: Work4MeAssetsPath.work4MeFont,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}

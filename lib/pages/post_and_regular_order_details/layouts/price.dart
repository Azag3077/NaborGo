import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/animated_widgets.dart';
import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';
import '../../../data/enums.dart';

class PriceLayout extends StatelessWidget {
  const PriceLayout(
    this.price, {
    super.key,
    this.materialCostDisbursed,
    this.status,
  });

  final num? price;
  final num? materialCostDisbursed;
  final RegularOrderStatus? status;

  @override
  Widget build(BuildContext context) {
    final hasMaterialCost = materialCostDisbursed != null && materialCostDisbursed! > 0;
    final remainingBalance = hasMaterialCost 
        ? (price ?? 0) - materialCostDisbursed!
        : price;
    final isCompleted = status == RegularOrderStatus.$Completed;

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
          child: (hasMaterialCost && isCompleted)
              ? Column(
                  children: [
                    // Total row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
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
                              'Total',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.0.spMin,
                                color: Colors.grey.shade900,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          price?.toPrice() ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20.0.spMin,
                            color: epicBlue,
                            fontFamily: Work4MeAssetsPath.work4MeFont,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Divider(height: 16.h, thickness: 1),
                    // Material Cost Paid row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 14.sp,
                              color: const Color(0xFF10B981),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Materials',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.0.spMin,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          materialCostDisbursed!.toPrice(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.0.spMin,
                            color: Colors.grey.shade800,
                            fontFamily: Work4MeAssetsPath.work4MeFont,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    // Workmanship row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 14.sp,
                              color: const Color(0xFF10B981),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Workmanship',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.0.spMin,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          remainingBalance?.toPrice() ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.0.spMin,
                            color: Colors.grey.shade800,
                            fontFamily: Work4MeAssetsPath.work4MeFont,
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : hasMaterialCost
                  ? Column(
                      children: [
                        // Total Cost row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Cost',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13.0.spMin,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              price?.toPrice() ?? '',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.0.spMin,
                                color: Colors.grey.shade800,
                                fontFamily: Work4MeAssetsPath.work4MeFont,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        // Material Cost Paid row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 14.sp,
                                  color: const Color(0xFF10B981),
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Material Cost Paid',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.0.spMin,
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '- ${materialCostDisbursed!.toPrice()}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.0.spMin,
                                color: const Color(0xFF10B981),
                                fontFamily: Work4MeAssetsPath.work4MeFont,
                              ),
                            ),
                          ],
                        ),
                        Divider(height: 16.h, thickness: 1),
                        // Remaining Balance row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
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
                                  'Remaining Balance',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.0.spMin,
                                    color: Colors.grey.shade900,
                                  ),
                                ),
                              ],
                            ),
                            CustomAnimatedSwitcher(
                              value: remainingBalance != null,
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
                                remainingBalance?.toPrice() ?? '',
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
                      ],
                    )
                  : Row(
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

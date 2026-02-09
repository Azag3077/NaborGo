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
    this.commissionAmount,
    this.transactionFee,
    this.isVendor = false,
  });

  final num? price;
  final num? materialCostDisbursed;
  final RegularOrderStatus? status;
  final num? commissionAmount;
  final num? transactionFee;
  final bool isVendor;

  @override
  Widget build(BuildContext context) {
    final hasMaterialCost = materialCostDisbursed != null && materialCostDisbursed! > 0;
    final remainingBalance = hasMaterialCost 
        ? (price ?? 0) - materialCostDisbursed!
        : price;
    final isCompleted = status == RegularOrderStatus.$Completed;
    final showCommissionBreakdown = isVendor && 
        commissionAmount != null && 
        commissionAmount! > 0 && 
        status == RegularOrderStatus.$Completed;
    // Vendor earnings = total minus commission and transaction fee (includes materials)
    final vendorEarnings = showCommissionBreakdown
        ? (price ?? 0) - commissionAmount! - (transactionFee ?? 0)
        : null;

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
                    if (showCommissionBreakdown) ...[
                      // Platform Fee row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 14.sp,
                                color: Colors.orange.shade700,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                'Platform Fee',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.0.spMin,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '- ${commissionAmount!.toPrice()}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15.0.spMin,
                              color: Colors.orange.shade700,
                              fontFamily: Work4MeAssetsPath.work4MeFont,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      // Transaction Fee row
                      if (transactionFee != null && transactionFee! > 0) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.credit_card,
                                  size: 14.sp,
                                  color: Colors.orange.shade700,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Transaction Fee',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.0.spMin,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '- ${transactionFee!.toPrice()}',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15.0.spMin,
                                color: Colors.orange.shade700,
                                fontFamily: Work4MeAssetsPath.work4MeFont,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                      ],
                      Divider(height: 16.h, thickness: 1),
                      // Your Earnings row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(6.0.sp),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8.0.r),
                                ),
                                child: Icon(
                                  Icons.account_balance_wallet,
                                  size: 16.0.sp,
                                  color: const Color(0xFF10B981),
                                ),
                              ),
                              10.0.horizontalSpace,
                              Text(
                                'Your Earnings',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.0.spMin,
                                  color: const Color(0xFF10B981),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            vendorEarnings?.toPrice() ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 20.0.spMin,
                              color: const Color(0xFF10B981),
                              fontFamily: Work4MeAssetsPath.work4MeFont,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      // Breakdown text
                      Text(
                        'Breakdown:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.0.spMin,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      SizedBox(height: 8.h),
                    ],
                    // Material Cost row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            SizedBox(width: showCommissionBreakdown ? 16.w : 0),
                            Icon(
                              Icons.construction,
                              size: 14.sp,
                              color: Colors.grey.shade600,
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
                            SizedBox(width: showCommissionBreakdown ? 16.w : 0),
                            Icon(
                              Icons.handyman,
                              size: 14.sp,
                              color: Colors.grey.shade600,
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
                        if (showCommissionBreakdown) ...[
                          SizedBox(height: 8.h),
                          // Platform Fee row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 14.sp,
                                    color: Colors.orange.shade700,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Platform Fee',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.0.spMin,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '- ${commissionAmount!.toPrice()}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.0.spMin,
                                  color: Colors.orange.shade700,
                                  fontFamily: Work4MeAssetsPath.work4MeFont,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.h),
                          // Payment Fee row
                          if (isCompleted && transactionFee != null && transactionFee! > 0)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.credit_card,
                                      size: 14.sp,
                                      color: Colors.orange.shade700,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'Transaction Fee',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.0.spMin,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '- ${transactionFee!.toPrice()}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15.0.spMin,
                                    color: Colors.orange.shade700,
                                    fontFamily: Work4MeAssetsPath.work4MeFont,
                                  ),
                                ),
                              ],
                            ),
                        ],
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
                                  (showCommissionBreakdown && isCompleted) ? 'Your Earnings' : 'Remaining Balance',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.0.spMin,
                                    color: (showCommissionBreakdown && isCompleted) ? const Color(0xFF10B981) : Colors.grey.shade900,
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
                                (showCommissionBreakdown && isCompleted)
                                  ? (vendorEarnings?.toPrice() ?? '')
                                  : (remainingBalance?.toPrice() ?? ''),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20.0.spMin,
                                  color: (showCommissionBreakdown && isCompleted) ? const Color(0xFF10B981) : epicBlue,
                                  fontFamily: Work4MeAssetsPath.work4MeFont,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        if (showCommissionBreakdown) ...[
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
                          // Platform Fee row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 14.sp,
                                    color: Colors.orange.shade700,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Platform Fee',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13.0.spMin,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                '- ${commissionAmount!.toPrice()}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.0.spMin,
                                  color: Colors.orange.shade700,
                                  fontFamily: Work4MeAssetsPath.work4MeFont,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          // Payment Fee row
                          if (isCompleted && transactionFee != null && transactionFee! > 0)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.credit_card,
                                      size: 14.sp,
                                      color: Colors.orange.shade700,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'Transaction Fee',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.0.spMin,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '- ${transactionFee!.toPrice()}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15.0.spMin,
                                    color: Colors.orange.shade700,
                                    fontFamily: Work4MeAssetsPath.work4MeFont,
                                  ),
                                ),
                              ],
                            ),
                          Divider(height: 16.h, thickness: 1),
                        ],
                        // Final amount row
                        Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(6.0.sp),
                          decoration: BoxDecoration(
                            color: showCommissionBreakdown 
                                ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                : epicBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                          child: Icon(
                            showCommissionBreakdown ? Icons.account_balance_wallet : Icons.payments_outlined,
                            size: 16.0.sp,
                            color: showCommissionBreakdown ? const Color(0xFF10B981) : epicBlue,
                          ),
                        ),
                        10.0.horizontalSpace,
                        Text(
                          showCommissionBreakdown ? (isCompleted ? 'Your Earnings' : 'Remaining Balance') : 'Total Cost',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14.0.spMin,
                            color: (showCommissionBreakdown && isCompleted) ? const Color(0xFF10B981) : Colors.grey.shade800,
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
                        showCommissionBreakdown 
                            ? (isCompleted ? (vendorEarnings?.toPrice() ?? '') : (((price ?? 0) - commissionAmount!).toPrice()))
                            : (price?.toPrice() ?? ''),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20.0.spMin,
                          color: (showCommissionBreakdown && isCompleted) ? const Color(0xFF10B981) : epicBlue,
                          fontFamily: Work4MeAssetsPath.work4MeFont,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                      ],
                    ),
        ),
        const Divider(),
      ],
    );
  }
}

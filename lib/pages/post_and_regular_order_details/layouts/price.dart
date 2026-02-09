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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Paid row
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
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isVendor ? 'Customer Paid' : 'Total Cost',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.0.spMin,
                                    color: Colors.grey.shade900,
                                  ),
                                ),
                                Text(
                                  isVendor ? 'Total amount paid by the customer' : 'Total amount for this order',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 11.0.spMin,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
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
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                    ),
                    // Materials row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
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
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.h),
                      child: Divider(height: 1, thickness: 1, color: Colors.grey.shade200),
                    ),
                    // Workmanship row (as deduction)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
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
                          '- ${remainingBalance?.toPrice() ?? ''}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.0.spMin,
                            color: Colors.grey.shade800,
                            fontFamily: Work4MeAssetsPath.work4MeFont,
                          ),
                        ),
                      ],
                    ),
                    if (showCommissionBreakdown) ...[
                      SizedBox(height: 12.h),
                      // Platform & Payment Fees section (white background)
                      Container(
                        padding: EdgeInsets.all(14.sp),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Platform & Payment Fees section header
                            Padding(
                              padding: EdgeInsets.only(bottom: 14.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Platform & Payment Fees',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.5.spMin,
                                      color: Colors.grey.shade900,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  Text(
                                    'Applied to full payment',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      fontSize: 11.0.spMin,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
                                      'NaborGo Platform Fee',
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
                            // Transaction Fee row
                            if (transactionFee != null && transactionFee! > 0) ...[
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 8.h),
                                child: Divider(height: 1, thickness: 0.5, color: Colors.grey.shade200),
                              ),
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
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      // You Receive section (green background)
                      Container(
                        padding: EdgeInsets.all(14.sp),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10.r),
                          border: Border.all(
                            color: const Color(0xFF10B981).withValues(alpha: 0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(6.0.sp),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8.0.r),
                                  ),
                                  child: Icon(
                                    Icons.account_balance_wallet,
                                    size: 16.0.sp,
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                                10.0.horizontalSpace,
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'You Receive',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14.0.spMin,
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                    Text(
                                      'Paid directly to your account',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 11.0.spMin,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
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
                      ),
                    ],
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showCommissionBreakdown && isCompleted) ...[
                          // Customer Paid row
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
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isVendor ? 'Customer Paid' : 'Total Cost',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.0.spMin,
                                          color: Colors.grey.shade900,
                                        ),
                                      ),
                                      Text(
                                        isVendor ? 'Total amount paid by the customer' : 'Total amount for this order',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 11.0.spMin,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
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
                          SizedBox(height: 12.h),
                          // Platform & Payment Fees section (white background)
                          Container(
                            padding: EdgeInsets.all(14.sp),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: Colors.grey.shade200,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Platform & Payment Fees section header
                                Padding(
                                  padding: EdgeInsets.only(bottom: 14.h),
                                  child: Text(
                                    'Platform & Payment Fees',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14.5.spMin,
                                      color: Colors.grey.shade900,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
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
                                          'NaborGo Platform Fee',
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
                                // Transaction Fee row
                                if (transactionFee != null && transactionFee! > 0) ...[
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8.h),
                                    child: Divider(height: 1, thickness: 0.5, color: Colors.grey.shade200),
                                  ),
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
                              ],
                            ),
                          ),
                          SizedBox(height: 12.h),
                          // You Receive section (green background)
                          Container(
                            padding: EdgeInsets.all(14.sp),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: const Color(0xFF10B981).withValues(alpha: 0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(6.0.sp),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF10B981).withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(8.0.r),
                                      ),
                                      child: Icon(
                                        Icons.account_balance_wallet,
                                        size: 16.0.sp,
                                        color: const Color(0xFF10B981),
                                      ),
                                    ),
                                    10.0.horizontalSpace,
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'You Receive',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.0.spMin,
                                            color: const Color(0xFF10B981),
                                          ),
                                        ),
                                        Text(
                                          'Paid directly to your account',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w400,
                                            fontSize: 11.0.spMin,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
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
                          ),
                        ] else ...[
                          // For non-completed or non-commission breakdown
                          Row(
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
                                    showCommissionBreakdown ? 'Remaining Balance' : 'Total Cost',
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
                                  showCommissionBreakdown 
                                      ? (((price ?? 0) - commissionAmount!).toPrice())
                                      : (price?.toPrice() ?? ''),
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
                      ],
                    ),
        ),
        const Divider(),
      ],
    );
  }
}

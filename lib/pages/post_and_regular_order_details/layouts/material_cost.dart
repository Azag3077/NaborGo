import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../core/extensions/num.dart';

class MaterialCostLayout extends StatelessWidget {
  const MaterialCostLayout({
    super.key,
    required this.requiresMaterialCost,
    required this.materialCostRequestedAmount,
    required this.materialCostDisbursedAmount,
    required this.onRequestMaterialCost,
  });

  final bool requiresMaterialCost;
  final num? materialCostRequestedAmount;
  final num? materialCostDisbursedAmount;
  final VoidCallback onRequestMaterialCost;

  @override
  Widget build(BuildContext context) {
    // Only show if material cost is required
    if (!requiresMaterialCost) return const SizedBox.shrink();

    final hasRequested = materialCostRequestedAmount != null && materialCostRequestedAmount! > 0;
    final hasDisbursed = materialCostDisbursedAmount != null && materialCostDisbursedAmount! > 0;

    return Container(
      margin: EdgeInsets.only(top: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: epicBlueSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: epicBlue.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: epicBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.construction,
                  color: epicBlue,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Material Cost',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0E0E0E),
                  ),
                ),
              ),
              if (hasRequested)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: hasDisbursed ? Colors.green.shade50 : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    hasDisbursed ? 'Paid' : 'Requested',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: hasDisbursed ? Colors.green.shade700 : Colors.orange.shade700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'This service requires upfront material costs',
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.black.withOpacity(0.6),
              height: 1.4,
            ),
          ),
          
          if (hasRequested) ...[
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Amount Requested:',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withOpacity(0.7),
                  ),
                ),
                Text(
                  materialCostRequestedAmount!.toPrice(),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
              ],
            ),
          ],

          if (hasDisbursed) ...[
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Amount Paid:',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.black.withOpacity(0.7),
                  ),
                ),
                Text(
                  materialCostDisbursedAmount!.toPrice(),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.green.shade700,
                  ),
                ),
              ],
            ),
          ],

          if (!hasRequested) ...[
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onRequestMaterialCost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: epicBlue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                icon: Icon(Icons.request_quote, size: 18.sp),
                label: Text(
                  'Request Material Cost',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

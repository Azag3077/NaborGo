import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../data/enums.dart';

class CancelEditAndReportAProblemLayout extends StatelessWidget {
  const CancelEditAndReportAProblemLayout({
    super.key,
    required this.status,
    required this.isCanceling,
    required this.isVendorPossiblyAwol,
    required this.isOnHold,
    required this.onCancelOrder,
    required this.onReportIssue,
    this.onEdit,
  });

  final bool isCanceling;
  final bool isVendorPossiblyAwol;
  final bool isOnHold;
  final RegularOrderStatus status;
  final VoidCallback onCancelOrder;
  final VoidCallback onReportIssue;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 32.0.h),
      child: Column(
        spacing: 8.0.h,
        children: <Widget>[
          if (status.isCreated ||
              status.isAccepted ||
              status.isPendingStartConfirmation)
            OutlinedButton(
              onPressed: isCanceling ? null : onCancelOrder,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade300, width: 1.5),
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: isCanceling
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.red.shade700,
                      ),
                    )
                  : Text(
                      'Cancel Order',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            )
          else if ((status.isStarted || status.isAwaitingPayment) &&
              !isOnHold) ...[
            Center(
              child: TextButton.icon(
                onPressed: onReportIssue,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.orange.shade700,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                ),
                icon: Icon(Icons.report_problem_outlined, size: 18.sp),
                label: Text(
                  'Report a Problem',
                  style: TextStyle(
                    fontSize: 15.sp,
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

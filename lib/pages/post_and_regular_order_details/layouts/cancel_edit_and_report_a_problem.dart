import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/app_buttons.dart';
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
            if (onEdit == null)
              AppButton.outlinedError(
                onPressed: onCancelOrder,
                isLoading: isCanceling,
                text: 'Cancel this order',
              )
            else
              Row(
                spacing: 12.0.w,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: AppButton.outlinedError(
                      onPressed: onCancelOrder,
                      isLoading: isCanceling,
                      text: 'Cancel this order',
                    ),
                  ),
                  Expanded(
                    child: AppButton.filled(
                      onPressed: isCanceling ? null : onEdit,
                      text: 'Edit',
                    ),
                  ),
                ],
              )
          else if ((status.isStarted || status.isAwaitingPayment) &&
              !isOnHold) ...[
            // AppButton.outlinedError(
            //   onPressed: onCancelOrder,
            //   isLoading: isCanceling,
            //   text: 'Cancel this order',
            // ),
            Center(
              child: Text(
                'Having issue with this order?',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Center(
              child: AppButton.outlinedPrimary(
                text: 'Report a Problem',
                onPressed: onReportIssue,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

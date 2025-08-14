import 'package:flutter/material.dart';
import '../../data/enums.dart';

/// Extension that provides consistent icon mapping for [RegularOrderStatus].
extension RegularOrderStatusIconExtension on RegularOrderStatus {
  /// Returns the correct icon for the given order status.
  IconData toStatusIcon({bool isOnHold = false}) {
    if (isOnHold) return Icons.pause_circle_filled_rounded;
    switch (this) {
      case RegularOrderStatus.$Accepted:
        return Icons.check_circle_rounded;
      case RegularOrderStatus.$Completed:
        return Icons.verified_rounded;
      case RegularOrderStatus.$Cancelled:
        return Icons.cancel_rounded;
      default:
        return Icons.hourglass_bottom_rounded;
    }
  }

  String displayText({required bool isCurrentUserCustomer, bool isOnHold = false}) {
    //if (isOnHold) return 'On Hold';

    switch (this) {
      case RegularOrderStatus.$Created:
        return 'Pending';
      case RegularOrderStatus.$Accepted:
        return 'Accepted';
      case RegularOrderStatus.$PendingStartConfirmation:
        return isCurrentUserCustomer
            ? 'Waiting for vendor to confirm start'
            : 'Waiting for your confirmation';
      case RegularOrderStatus.$Started:
        return 'In progress';
      case RegularOrderStatus.$AwaitingPayment:
        return isCurrentUserCustomer
            ? 'Please complete payment'
            : 'Waiting for customer payment';
      case RegularOrderStatus.$Completed:
        return 'Completed';
      case RegularOrderStatus.$Rejected:
        return 'Rejected';
      case RegularOrderStatus.$Cancelled:
        return 'Cancelled';
      case RegularOrderStatus.$Available:
        return 'Available';
      case RegularOrderStatus.$Pending:
        return 'Pending';
      case RegularOrderStatus.$Active:
        return 'Active';
      case RegularOrderStatus.$Lost:
        return 'Lost';
    }
  }
}
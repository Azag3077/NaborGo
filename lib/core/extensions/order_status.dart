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
}
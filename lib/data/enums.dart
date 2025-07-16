import 'package:flutter/material.dart';

import '../core/extensions/string.dart';

enum Role {
  customer,
  vendor;

  bool get isCurrentUserCustomer => this == customer;

  bool get isVendor => this == vendor;
}

// enum OrderStatus {
//   pending('Pending', 'Created'),
//   onGoing('On-Going', 'Accepted'),
//   completed('Completed', 'Completed'),
//   canceled('Canceled', 'Canceled');
//
//   const OrderStatus(
//     this.title,
//     this.serverName,
//   );
//
//   final String title;
//   final String serverName;
//
//   bool get isPending => this == OrderStatus.pending;
//
//   bool get isOnGoing => this == OrderStatus.onGoing;
//
//   bool get isCompleted => this == OrderStatus.completed;
//
//   static OrderStatus parse(String status) =>
//       OrderStatus.values.firstWhere((e) => e.title == status);
// }

enum FeedStatus {
  $Pending('Pending'),
  $Active('Active'),
  $AwaitingPayment('Awaiting Payment'),
  $Completed('Closed');

  const FeedStatus(this.title);

  final String title;

  String get _name => name.replaceAll(r'$', '');

  bool get isPending => this == FeedStatus.$Pending;

  bool get isActive => this == FeedStatus.$Active;

  bool get isAwaitingPayment => this == FeedStatus.$AwaitingPayment;

  bool get isClosed => this == FeedStatus.$Completed;

  static FeedStatus parse(String status) =>
      FeedStatus.values.singleWhere((e) => e._name == status);

  Color get bgColor {
    switch (this) {
      case FeedStatus.$Pending:
        return const Color(0xFFFFF2B2);
      case FeedStatus.$Active:
        return const Color(0xFF34A852);
      case FeedStatus.$AwaitingPayment:
        return const Color(0xFFEF6C00);
      case FeedStatus.$Completed:
        return const Color(0xFF706D74);
    }
  }

  Color get fgColor {
    switch (this) {
      case FeedStatus.$Pending:
        return const Color(0xFF222222);
      case FeedStatus.$Active:
        return Colors.white;
      case FeedStatus.$AwaitingPayment:
        return const Color(0xFFFFF3E0);
      case FeedStatus.$Completed:
        return Colors.white;
    }
  }
}

enum RegularOrderStatus {
  $Created,
  $Accepted,
  $PendingStartConfirmation,
  $Started,
  $AwaitingPayment,
  $Completed,
  $Rejected,
  $Cancelled,

  /// Only related to post order
  $Available,
  $Pending,
  // $Accepted,
  $Active,
  // $AwaitingPayment,
  // $Completed,
  $Lost;

  bool get isCreated => this == $Created;

  bool get isAccepted => this == $Accepted;

  bool get isPending => this == $Pending;

  bool get isAvailable => this == $Available;

  bool get isActive => this == $Active;

  bool get isLost => this == $Lost;

  bool get isPendingStartConfirmation => this == $PendingStartConfirmation;

  bool get isStarted => this == $Started;

  bool get isAwaitingPayment => this == $AwaitingPayment;

  bool get isCompleted => this == $Completed;

  bool get isRejected => this == $Rejected;

  bool get isCancelled => this == $Cancelled;

  String get label => name.replaceAll(r'$', '');

  String get text => label.camelCaseToWords
      .split('')
      .reversed
      .join()
      .replaceFirst(' ', '\n')
      .split('')
      .reversed
      .join();

  static RegularOrderStatus parse(String str) =>
      values.singleWhere((e) => e.label == str);

  Color get fgColor {
    switch (this) {
      case $Available:
      case $Active:
      case $Pending:
      case $Created:
        return const Color(0xFFE0F7FA);
      case $Accepted:
        return Colors.white;
      case $PendingStartConfirmation:
      case $Started:
      case $AwaitingPayment:
        return const Color(0xFFFFF3E0);
      case $Completed:
        return const Color(0xFFE3F2FD);
      case $Rejected:
      case $Cancelled:
      case $Lost:
        return const Color(0xFFFFEBEE);
    }

    // switch (this) {
    //   case RegularOrderStatus.$Available:
    //     return const Color(0xFFE0F7FA);
    //   case RegularOrderStatus.$Pending:
    //     return Colors.grey.shade700;
    //   case RegularOrderStatus.$Accepted:
    //   case RegularOrderStatus.$Active:
    //     return Colors.white;
    //   case RegularOrderStatus.$AwaitingPayment:
    //     return const Color(0xFFFFF3E0);
    //   case RegularOrderStatus.$Completed:
    //     return const Color(0xFFE3F2FD);
    //   case RegularOrderStatus.$Lost:
    //     return const Color(0xFFFFEBEE);
    // }
  }

  Color get bgColor {
    switch (this) {
      case $Created:
      case $Active:
      case $Pending:
      case $Available:
        return const Color(0xFF006064);
      case $Accepted:
        return const Color(0xFFDADBE0);
      case $PendingStartConfirmation:
        return const Color(0xFF2E7D32);
      case $Started:
      case $AwaitingPayment:
        return const Color(0xFFEF6C00);
      case $Completed:
        return const Color(0xFF1565C0);
      case $Rejected:
      case $Cancelled:
      case $Lost:
        return const Color(0xFFB71C1C);
    }
    // switch (this) {
    //   case RegularOrderStatus.$Available:
    //     return const Color(0xFF006064);
    //   case RegularOrderStatus.$Pending:
    //     return const Color(0xFFDADBE0);
    //   case RegularOrderStatus.$Accepted:
    //   case RegularOrderStatus.$Active:
    //     return const Color(0xFF2E7D32);
    //   case RegularOrderStatus.$AwaitingPayment:
    //     return const Color(0xFFEF6C00);
    //   case RegularOrderStatus.$Completed:
    //     return const Color(0xFF1565C0);
    //   case RegularOrderStatus.$Lost:
    //     return const Color(0xFFB71C1C);
    // }
  }
}

enum OrderTab {
  $Active,
  $Completed,
  $Cancelled;

  bool get isActive => this == $Active;

  bool get isCompleted => this == $Completed;

  bool get isCancelled => this == $Cancelled;

  String get label => name.replaceAll(r'$', '');

  static OrderTab parse(String str) =>
      OrderTab.values.singleWhere((e) => e.label == str);
}

enum AuthType {
  apple,
  facebook,
  google,
  email;

  bool get isEmail => this == AuthType.email;
}

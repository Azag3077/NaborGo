import 'package:flutter/material.dart';

import '../core/extensions/string.dart';

enum Role { customer, vendor, admin }

enum OrderStatus {
  pending('Pending', 'Created'),
  onGoing('On-Going', 'Accepted'),
  completed('Completed', 'Completed'),
  canceled('Canceled', 'Canceled');

  const OrderStatus(
    this.title,
    this.serverName,
  );

  final String title;
  final String serverName;

  bool get isPending => this == OrderStatus.pending;

  bool get isOnGoing => this == OrderStatus.onGoing;

  bool get isCompleted => this == OrderStatus.completed;

  static OrderStatus parse(String status) =>
      OrderStatus.values.firstWhere((e) => e.title == status);
}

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
  $Cancelled;

  bool get isCreated => this == $Created;

  bool get isAccepted => this == $Accepted;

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
      RegularOrderStatus.values.singleWhere((e) => e.label == str);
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

enum VerificationType {
  phone(1),
  email(2);

  final int value;

  const VerificationType(this.value);

  bool get isEmail => this == VerificationType.email;
}

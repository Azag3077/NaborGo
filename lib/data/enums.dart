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
  $Closed('Closed');

  const FeedStatus(this.title);

  final String title;

  bool get isPending => this == FeedStatus.$Pending;

  bool get isActive => this == FeedStatus.$Active;

  bool get isClosed => this == FeedStatus.$Closed;

  static FeedStatus parse(String status) =>
      FeedStatus.values.singleWhere((e) => e.title == status);
}

enum TaskStatus {
  $Created,
  $Accepted,
  $PendingStartConfirmation,
  $Started,
  $Completed,
  $Rejected,
  $Cancelled;

  String get label => name.replaceAll(r'$', '');

  static TaskStatus parse(String str) =>
      TaskStatus.values.singleWhere((e) => e.label == str);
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

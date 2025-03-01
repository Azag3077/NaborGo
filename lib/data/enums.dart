enum Role { customer, vendor, admin }

enum OrderStatus {
  pending('Pending', 'Created'),
  onGoing('On-Going', 'Accepted'),
  completed('Completed', 'Completed');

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

enum SignInProvider {google, facebook, apple}

enum VerificationType {
  phone(1),
  email(2);

  final int value;
  const VerificationType(this.value);
}
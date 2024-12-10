class Orders {
  const Orders({
    this.totalCount = 0,
    this.orders = const [],
  });

  final int totalCount;
  final List<OrderDetails> orders;

  factory Orders.fromJson(Map<String, dynamic> json) {
    return Orders(
      totalCount: json['totalCount'],
      orders: (json['data'] as List)
          .map<OrderDetails>((json) => OrderDetails.fromJson(json))
          .toList(),
    );
  }
}

class OrderDetails {
  OrderDetails({
    required this.id,
    required this.customerFirstName,
    required this.customerLastName,
    required this.photoFileUri,
    required this.city,
    required this.acceptedDate,
    required this.completedDate,
    required this.status,
    required this.paymentDate,
    required this.amount,
  });

  final String id;
  final String customerFirstName;
  final String customerLastName;
  final String photoFileUri;
  final String city;
  final OrderStatus status;
  final num amount;
  final DateTime acceptedDate;
  final DateTime completedDate;
  final DateTime paymentDate;

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      id: json['id'],
      customerFirstName: json['customerFirstName'],
      customerLastName: json['customerLastName'],
      photoFileUri: json['photoFileUri'],
      city: json['city'],
      status: OrderStatus.getStatus(json['status']),
      amount: json['amount'],
      acceptedDate: DateTime.parse(json['acceptedDate']),
      completedDate: DateTime.parse(json['completedDate']),
      paymentDate: DateTime.parse(json['paymentDate']),
    );
  }
}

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

  static OrderStatus getStatus(String status) =>
      OrderStatus.values.firstWhere((e) => e.title == status);
}

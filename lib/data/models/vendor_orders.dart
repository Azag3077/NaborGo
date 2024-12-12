class VendorOrders {
  const VendorOrders({
    this.totalCount = 0,
    this.orders = const [],
  });

  final int totalCount;
  final List<VendorOrder> orders;

  factory VendorOrders.fromJson(Map<String, dynamic> json) {
    return VendorOrders(
      totalCount: json['totalCount'],
      orders: (json['data'] as List)
          .map<VendorOrder>((json) => VendorOrder.fromJson(json))
          .toList(),
    );
  }
}

class VendorOrder {
  VendorOrder({
    required this.id,
    required this.customerFirstName,
    required this.customerLastName,
    required this.photoFileUri,
    this.city,
    this.acceptedDate,
    this.completedDate,
  });

  final String id;
  final String customerFirstName;
  final String customerLastName;
  final String photoFileUri;
  final String? city;
  final DateTime? acceptedDate;
  final DateTime? completedDate;

  String get customerFullName => '$customerFirstName $customerLastName';

  factory VendorOrder.fromJson(Map<String, dynamic> json) {
    return VendorOrder(
      id: json['id'],
      customerFirstName: json['customerFirstName'],
      customerLastName: json['customerLastName'],
      photoFileUri: json['photoFileUri'],
      city: json['city'],
      acceptedDate: DateTime.tryParse(json['acceptedDate'] ?? ''),
      completedDate: DateTime.tryParse(json['completedDate'] ?? ''),
    );
  }
}

class VendorOrderDetails {
  VendorOrderDetails({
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
  final num amount;
  final VendorOrderStatus status;
  final DateTime acceptedDate;
  final DateTime completedDate;
  final DateTime paymentDate;

  factory VendorOrderDetails.fromJson(Map<String, dynamic> json) {
    return VendorOrderDetails(
      id: json['id'],
      customerFirstName: json['customerFirstName'],
      customerLastName: json['customerLastName'],
      photoFileUri: json['photoFileUri'],
      city: json['city'],
      amount: json['amount'],
      status: VendorOrderStatus.parse(json['status']),
      acceptedDate: DateTime.parse(json['acceptedDate']),
      completedDate: DateTime.parse(json['completedDate']),
      paymentDate: DateTime.parse(json['paymentDate']),
    );
  }
}

enum VendorOrderStatus {
  pending('Pending', 'Created'),
  onGoing('On-Going', 'Accepted'),
  completed('Completed', 'Completed');

  const VendorOrderStatus(
    this.title,
    this.serverName,
  );

  final String title;
  final String serverName;

  static VendorOrderStatus parse(String status) =>
      VendorOrderStatus.values.firstWhere((e) => e.title == status);
}

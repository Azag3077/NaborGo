class CustomerOrders {
  const CustomerOrders({
    this.totalCount = 0,
    this.orders = const [],
  });

  final int totalCount;
  final List<CustomerOrder> orders;

  factory CustomerOrders.fromJson(Map<String, dynamic> json) {
    return CustomerOrders(
      totalCount: json['totalCount'],
      orders: (json['data'] as List)
          .map<CustomerOrder>((json) => CustomerOrder.fromJson(json))
          .toList(),
    );
  }
}

class CustomerOrder {
  CustomerOrder({
    required this.id,
    required this.vendorName,
    required this.photoFileUri,
    this.city,
    required this.createdOn,
    this.acceptedDate,
    this.completedDate,
  });

  final String id;
  final String vendorName;
  final String photoFileUri;
  final String? city;
  final DateTime createdOn;
  final DateTime? acceptedDate;
  final DateTime? completedDate;

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    return CustomerOrder(
      id: json['id'],
      vendorName: json['vendorName'],
      photoFileUri: json['photoFileUri'],
      city: json['city'],
      createdOn: DateTime.parse(json['createdOn']),
      acceptedDate: DateTime.tryParse(json['acceptedDate'] ?? ''),
      completedDate: DateTime.tryParse(json['completedDate'] ?? ''),
    );
  }
}

class CustomerOrderDetails {
  CustomerOrderDetails({
    required this.id,
    required this.vendorName,
    required this.photoFileUri,
    required this.city,
    required this.createdOn,
    required this.acceptedDate,
    required this.completedDate,
    required this.vendorServiceId,
    required this.rating,
    required this.status,
  });

  final String id;
  final String vendorName;
  final String photoFileUri;
  final String city;
  final DateTime createdOn;
  final DateTime acceptedDate;
  final DateTime completedDate;
  final String vendorServiceId;
  final double rating;
  final CustomerOrderStatus status;

  factory CustomerOrderDetails.fromJson(Map<String, dynamic> json) {
    return CustomerOrderDetails(
      id: json['id'],
      vendorName: json['vendorName'],
      photoFileUri: json['photoFileUri'],
      city: json['city'],
      createdOn: DateTime.parse(json['createdOn']),
      acceptedDate: DateTime.parse(json['acceptedDate']),
      completedDate: DateTime.parse(json['completedDate']),
      vendorServiceId: json['vendorServiceId'],
      rating: json['rating'],
      status: CustomerOrderStatus.parse(json['status']),
    );
  }
}

enum CustomerOrderStatus {
  pending('Pending', 'Created'),
  onGoing('On-Going', 'Accepted'),
  completed('Completed', 'Completed');

  const CustomerOrderStatus(
    this.title,
    this.serverName,
  );

  final String title;
  final String serverName;

  static CustomerOrderStatus parse(String status) =>
      CustomerOrderStatus.values.firstWhere((e) => e.title == status);
}

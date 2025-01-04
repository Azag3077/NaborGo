import '../enums.dart';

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
  final OrderStatus status;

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
      status: OrderStatus.parse(json['status']),
    );
  }
}

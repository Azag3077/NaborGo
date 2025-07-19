import '../enums.dart';
import 'customer_orders.dart';

class VendorOrder {
  VendorOrder({
    required this.id,
    required this.price,
    required this.serviceAction,
    required this.otherPartyName,
    required this.otherPartyPhotoFileUri,
    required this.createdOn,
    required this.statusDateChanged,
    required this.status,
    required this.postId,
    required this.onHold,
    this.extraDetails,
    this.hasExtra = false,
  });

  final String id;
  final num price;
  final String serviceAction;
  final String otherPartyName;
  final String? otherPartyPhotoFileUri;
  final DateTime createdOn;
  final DateTime statusDateChanged;
  final RegularOrderStatus status;
  final int? postId;
  final bool onHold;
  final bool hasExtra;
  final OrderExtraDetails? extraDetails;

  factory VendorOrder.fromJson(Map<String, dynamic> json) {
    return VendorOrder(
      id: json['id'],
      price: json['price'],
      serviceAction: json['serviceAction'],
      otherPartyName: json['otherPartyName'],
      otherPartyPhotoFileUri: json['otherPartyPhotoFileUri'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      statusDateChanged:
          DateTime.parse(json['statusDateChanged'] + 'Z').toUtc(),
      status: RegularOrderStatus.parse(json['status']),
      postId: json['postId'],
      onHold: json['onHold'],
      // hasExtra: hasExtra,
      extraDetails: false ? OrderExtraDetails.fromJson(json) : null,
    );
  }

  OrderDetails toOrderDetails() {
    return OrderDetails(
      id: id,
      otherPartyName: otherPartyName,
      otherPartyPhotoFileUri: otherPartyPhotoFileUri,
      serviceAction: serviceAction,
      createdOn: createdOn,
      statusDateChanged: statusDateChanged,
      status: status,
      postId: postId,
      isCurrentUserCustomer: false,
      onHold: onHold,
      extraDetails: null,
      hasExtra: false,
      price: price,
    );
  }

  VendorOrder copyWith({
    String? id,
    num? price,
    String? serviceAction,
    String? otherPartyName,
    String? otherPartyPhotoFileUri,
    DateTime? createdOn,
    DateTime? statusDateChanged,
    RegularOrderStatus? status,
    int? postId,
    bool? onHold,
    OrderExtraDetails? extraDetails,
  }) {
    return VendorOrder(
      id: id ?? this.id,
      price: price ?? this.price,
      serviceAction: serviceAction ?? this.serviceAction,
      otherPartyName: otherPartyName ?? this.otherPartyName,
      otherPartyPhotoFileUri:
          otherPartyPhotoFileUri ?? this.otherPartyPhotoFileUri,
      createdOn: createdOn ?? this.createdOn,
      statusDateChanged: statusDateChanged ?? this.statusDateChanged,
      status: status ?? this.status,
      postId: postId ?? this.postId,
      onHold: onHold ?? this.onHold,
      extraDetails: extraDetails ?? this.extraDetails,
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
  final RegularOrderStatus status;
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
      status: RegularOrderStatus.parse(json['status']),
      acceptedDate: DateTime.parse(json['acceptedDate']),
      completedDate: DateTime.parse(json['completedDate']),
      paymentDate: DateTime.parse(json['paymentDate']),
    );
  }
}

import '../enums.dart';

class CustomerOrder {
  CustomerOrder({
    required this.id,
    required this.vendorName,
    required this.vendorPhotoFileUri,
    this.price,
    required this.serviceAction,
    required this.createdOn,
    required this.statusDateChanged,
    required this.status,
    required this.reference,
    required this.postId,
    required this.isCustomer,
  });

  final String id;
  final String vendorName;
  final String? vendorPhotoFileUri;
  final num? price;
  final String serviceAction;
  final DateTime createdOn;
  final DateTime statusDateChanged;
  final RegularOrderStatus status;
  final String reference;
  final int? postId;
  final bool isCustomer;

  factory CustomerOrder.fromJson(Map<String, dynamic> json) {
    return CustomerOrder(
      id: json['id'],
      vendorName: json['vendorName'],
      vendorPhotoFileUri: json['vendorPhotoFileUri'],
      price: json['price'],
      serviceAction: json['serviceAction'],
      createdOn: DateTime.parse(json['createdOn']),
      statusDateChanged: DateTime.parse(json['statusDateChanged']),
      status: RegularOrderStatus.parse(json['status']),
      reference: json['reference'],
      postId: json['postId'],
      isCustomer: json['isCustomer'],
    );
  }
}

class CustomerOrderDetails {
  CustomerOrderDetails({
    required this.serviceName,
    required this.requestMessage,
    required this.vendorAverageRating,
    required this.vendorReviewCount,
    required this.customerAddress,
    required this.acceptedDate,
    required this.completedDate,
    required this.fileUris,
    required this.price,
    required this.priceAgreed,
    required this.priceLastProposedByCurrentUser,
  });

  final String serviceName;
  final String? requestMessage;
  final double? vendorAverageRating;
  final int? vendorReviewCount;
  final String customerAddress;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final List<String> fileUris;
  final num? price;
  final bool priceAgreed;
  final bool priceLastProposedByCurrentUser;

  factory CustomerOrderDetails.fromJson(Map<String, dynamic> json) {
    return CustomerOrderDetails(
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      vendorAverageRating: json['vendorAverageRating'],
      vendorReviewCount: json['vendorReviewCount'],
      customerAddress: json['customerAddress'],
      price: json['price'],
      priceAgreed: json['priceAgreed'],
      priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
      acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }

  CustomerOrderDetails merge(CustomerOrderDetails details) {
    return CustomerOrderDetails(
      serviceName: details.serviceName,
      requestMessage: details.requestMessage,
      vendorAverageRating: details.vendorAverageRating,
      vendorReviewCount: details.vendorReviewCount,
      customerAddress: details.customerAddress,
      acceptedDate: details.acceptedDate,
      completedDate: details.completedDate,
      fileUris: details.fileUris,
      price: details.price,
      priceAgreed: details.priceAgreed,
      priceLastProposedByCurrentUser: details.priceLastProposedByCurrentUser,
    );
  }
}

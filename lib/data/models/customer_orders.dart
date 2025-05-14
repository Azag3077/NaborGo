import '../enums.dart';

// "serviceName": "string",
// "requestMessage": "string",
// "vendorRating": 0,
// "vendorReviewCount": 0,
// "customerAddress": "string",
// "acceptedDate": "2025-05-13T23:09:01.994Z",
// "completedDate": "2025-05-13T23:09:01.994Z",
// "fileUris": [
// "string"
// ],
// "createdOn": "2025-05-13T23:09:01.994Z",
// "status": "Created",
// "vendorName": "string",
// "vendorPhotoFileUri": "string",
// "reference": "3fa85f64-5717-4562-b3fc-2c963f66afa6"
class CustomerOrder {
  CustomerOrder({
    required this.id,
    required this.vendorName,
    required this.vendorPhotoFileUri,
    this.price,
    required this.serviceAction,
    required this.createdOn,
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
    required this.vendorRating,
    required this.vendorReviewCount,
    required this.customerAddress,
    required this.acceptedDate,
    required this.completedDate,
    required this.fileUris,
  });

  final String serviceName;
  final String? requestMessage;
  final double? vendorRating;
  final int? vendorReviewCount;
  final String customerAddress;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final List<String> fileUris;

  factory CustomerOrderDetails.fromJson(Map<String, dynamic> json) {
    return CustomerOrderDetails(
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      vendorRating: json['vendorRating'],
      vendorReviewCount: json['vendorReviewCount'],
      customerAddress: json['customerAddress'],
      acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }
}

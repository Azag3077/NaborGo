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
  final num? price;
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
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toLocal(),
      statusDateChanged:
          DateTime.parse(json['statusDateChanged'] + 'Z').toLocal(),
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
  const VendorOrderDetails({
    required this.reference,
    required this.serviceName,
    required this.requestMessage,
    required this.customerAddress,
    required this.status,
    required this.acceptedDate,
    required this.completedDate,
    required this.startedDate,
    required this.price,
    required this.priceAgreed,
    required this.priceLastProposedByCurrentUser,
    required this.startAgreed,
    required this.startAgreementReinitiated,
    required this.cancelledByCurrentUser,
    required this.dispute,
    required this.fileUris,
    required this.paymentDate,
    required this.amount,
    required this.vendorWillBeLate,
    required this.vendorMovementDeadline,
  });

  final String reference;
  final String serviceName;
  final String? requestMessage;
  final String customerAddress;
  final RegularOrderStatus status;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final DateTime? startedDate;
  final DateTime? vendorMovementDeadline;
  final num? price;
  final bool priceAgreed;
  final bool priceLastProposedByCurrentUser;
  final bool? startAgreed;
  final bool startAgreementReinitiated;
  final bool cancelledByCurrentUser;
  final bool? vendorWillBeLate;
  final Dispute? dispute;
  final List<String> fileUris;
  final DateTime? paymentDate;
  final num amount;

  factory VendorOrderDetails.fromJson(Map<String, dynamic> json) {
    return VendorOrderDetails(
      reference: json['reference'],
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      customerAddress: json['customerAddress'],
      vendorWillBeLate: json['vendorWillBeLate'],
      status: RegularOrderStatus.parse(json['status']),
      acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      paymentDate: DateTime.tryParse('${json['paymentDate']}Z')?.toUtc(),
      startedDate: DateTime.tryParse('${json['startedDate']}Z')?.toUtc(),
      vendorMovementDeadline:
          DateTime.tryParse('${json['vendorMovementDeadline']}Z')?.toUtc(),
      price: json['price'],
      priceAgreed: json['priceAgreed'],
      priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
      cancelledByCurrentUser: json['cancelledByCurrentUser'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
      fileUris: List<String>.from(json['fileUris']),
      amount: json['amount'],
    );
  }

  VendorOrderDetails copyWith({
    String? reference,
    String? serviceName,
    String? requestMessage,
    String? customerAddress,
    RegularOrderStatus? status,
    DateTime? acceptedDate,
    DateTime? completedDate,
    num? price,
    bool? priceAgreed,
    bool? priceLastProposedByCurrentUser,
    bool? startAgreed,
    bool? startAgreementReinitiated,
    bool? cancelledByCurrentUser,
    bool? vendorWillBeLate,
    Dispute? dispute,
    List<String>? fileUris,
    DateTime? paymentDate,
    DateTime? startedDate,
    DateTime? vendorMovementDeadline,
    num? amount,
  }) {
    return VendorOrderDetails(
      reference: reference ?? this.reference,
      serviceName: serviceName ?? this.serviceName,
      requestMessage: requestMessage ?? this.requestMessage,
      customerAddress: customerAddress ?? this.customerAddress,
      status: status ?? this.status,
      acceptedDate: acceptedDate ?? this.acceptedDate,
      completedDate: completedDate ?? this.completedDate,
      price: price ?? this.price,
      priceAgreed: priceAgreed ?? this.priceAgreed,
      priceLastProposedByCurrentUser:
          priceLastProposedByCurrentUser ?? this.priceLastProposedByCurrentUser,
      startAgreed: startAgreed ?? this.startAgreed,
      startAgreementReinitiated:
          startAgreementReinitiated ?? this.startAgreementReinitiated,
      cancelledByCurrentUser:
          cancelledByCurrentUser ?? this.cancelledByCurrentUser,
      dispute: dispute ?? this.dispute,
      fileUris: fileUris ?? this.fileUris,
      paymentDate: paymentDate ?? this.paymentDate,
      startedDate: startedDate ?? this.startedDate,
      vendorMovementDeadline:
          vendorMovementDeadline ?? this.vendorMovementDeadline,
      vendorWillBeLate: vendorWillBeLate ?? this.vendorWillBeLate,
      amount: amount ?? this.amount,
    );
  }
}

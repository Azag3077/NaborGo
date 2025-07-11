import 'package:intl/intl.dart';

import '../enums.dart';
import '../network/api_services/dispute.dart';

class CustomerFullOrderDetails {
  CustomerFullOrderDetails(
      {required this.id,
      required this.vendorName,
      required this.vendorPhotoFileUri,
      required this.serviceAction,
      required this.createdOn,
      required this.statusDateChanged,
      required this.status,
      required this.reference,
      required this.isCurrentUserCustomer,
      required this.onHold,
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
      required this.hasReviewed,
      required this.isVendorPossiblyAwol,
      required this.startAgreementReinitiated,
      required this.priceLastProposedByCurrentUser,
      required this.cancelledByCurrentUser,
      this.dispute,
      this.startAgreed,
      this.postId});

  final String id;
  final String vendorName;
  final String serviceAction;
  final DateTime createdOn;
  final DateTime statusDateChanged;
  final RegularOrderStatus status;
  final String reference;
  final bool isCurrentUserCustomer;
  final bool onHold;
  final String serviceName;
  final String customerAddress;
  final List<String> fileUris;
  final bool priceAgreed;
  final bool hasReviewed;
  final bool isVendorPossiblyAwol;
  final bool startAgreementReinitiated;
  final bool priceLastProposedByCurrentUser;
  final bool cancelledByCurrentUser;

  final String? vendorPhotoFileUri;
  final Dispute? dispute;
  final num? price;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final String? requestMessage;
  final double? vendorAverageRating;
  final int? vendorReviewCount;
  final bool? startAgreed;
  final int? postId;

  factory CustomerFullOrderDetails.fromJsonString(Map<String, dynamic> json) {
    return CustomerFullOrderDetails(
      id: json['Id'],
      vendorName: json['OtherPartyName'],
      vendorPhotoFileUri: json['OtherPartyPhotoFileUri'],
      serviceAction: json['ServiceAction'],
      createdOn: DateFormat('M/d/yyyy h:mm:ss a').parseUtc(json['CreatedOn']),
      statusDateChanged:
          DateFormat('M/d/yyyy h:mm:ss a').parseUtc(json['StatusDateChanged']),
      status: RegularOrderStatus.parse(json['Status']),
      reference: json['Reference'],
      isCurrentUserCustomer: bool.parse(json['IsCurrentUserCustomer'].toLowerCase()),
      onHold: bool.parse(json['OnHold'].toLowerCase()),
      serviceName: json['ServiceName'],
      requestMessage: json['RequestMessage'],
      postId: json['PostId'] != null
          ? int.tryParse(json['PostId'].toString())
          : null,
      vendorAverageRating: double.tryParse('${json['vendorAverageRating']}'),
      vendorReviewCount: json['VendorReviewCount'] != null
          ? int.tryParse(json['VendorReviewCount'].toString())
          : null,
      customerAddress: json['CustomerAddress'],
      price: json['Price'] != null
          ? double.tryParse(json['Price'].toString())
          : null,
      priceAgreed: bool.parse(json['PriceAgreed'].toLowerCase()),
      hasReviewed:
          bool.tryParse(json['HasReviewed']?.toLowerCase() ?? '') ?? false,
      dispute: json['Dispute'] == null || json['Dispute'].toString().isEmpty
          ? null
          : Dispute.fromJson(json['Dispute']),
      isVendorPossiblyAwol:
          bool.tryParse(json['IsVendorPossiblyAwol']?.toLowerCase() ?? '') ??
              false,
      startAgreed: (json['StartAgreed'] == null ||
              json['StartAgreed'].toString().isEmpty)
          ? null
          : bool.parse(json['StartAgreed'].toLowerCase()),
      startAgreementReinitiated:
          bool.parse(json['StartAgreementReinitiated'].toLowerCase()),
      priceLastProposedByCurrentUser:
          bool.parse(json['PriceLastProposedByCurrentUser'].toLowerCase()),
      cancelledByCurrentUser:
          bool.parse(json['CancelledByCurrentUser'].toLowerCase()),
      acceptedDate: DateTime.tryParse('${json['AcceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['CompletedDate']}Z')?.toUtc(),
      fileUris: (json['fileUris'] != null)
          ? (json['fileUris'] as List).cast<String>()
          : <String>[],
    );
  }

  factory CustomerFullOrderDetails.fromJson(Map<String, dynamic> json) {
    return CustomerFullOrderDetails(
        id: json['id'],
        vendorName: json['vendorName'],
        vendorPhotoFileUri: json['vendorPhotoFileUri'],
        serviceAction: json['serviceAction'],
        createdOn: DateTime.parse(json['createdOn']),
        statusDateChanged: DateTime.parse(json['statusDateChanged']),
        status: RegularOrderStatus.parse(json['status']),
        reference: json['reference'],
        isCurrentUserCustomer: json['isCurrentUserCustomer'],
        onHold: json['onHold'],
        serviceName: json['serviceName'],
        requestMessage: json['requestMessage'],
        vendorAverageRating: (json['vendorAverageRating'] as num?)?.toDouble(),
        vendorReviewCount: json['vendorReviewCount'],
        customerAddress: json['customerAddress'],
        price: json['price'],
        priceAgreed: json['priceAgreed'],
        hasReviewed: json['hasReviewed'],
        startAgreed: json['startAgreed'],
        dispute:
            json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
        isVendorPossiblyAwol: json['isVendorPossiblyAwol'] ?? false,
        startAgreementReinitiated: json['startAgreementReinitiated'],
        cancelledByCurrentUser: json['cancelledByCurrentUser'],
        priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
        acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
        completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
        fileUris: (json['fileUris'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            []);
  }

  CustomerOrder toOrder() {
    return CustomerOrder(
      id: id,
      vendorName: vendorName,
      vendorPhotoFileUri: vendorPhotoFileUri,
      price: price,
      serviceAction: serviceAction,
      createdOn: createdOn,
      statusDateChanged: statusDateChanged,
      status: status,
      reference: reference,
      postId: null,
      isCurrentUserCustomer: isCurrentUserCustomer,
    );
  }

  OrderDetails toOrderDetails() {
    return OrderDetails(
      id: id,
      otherPartyName: vendorName,
      otherPartyPhotoFileUri: vendorPhotoFileUri,
      serviceAction: serviceAction,
      createdOn: createdOn,
      statusDateChanged: statusDateChanged,
      status: status,
      postId: postId,
      isCurrentUserCustomer: isCurrentUserCustomer,
      onHold: onHold,
      hasExtra: true,
      extraDetails: OrderExtraDetails(
        serviceName: serviceName,
        requestMessage: requestMessage,
        vendorAverageRating: vendorAverageRating,
        vendorReviewCount: vendorReviewCount,
        customerAddress: customerAddress,
        reference: reference,
        acceptedDate: acceptedDate,
        completedDate: completedDate,
        fileUris: fileUris,
        price: price,
        status: status,
        priceAgreed: priceAgreed,
        hasReviewed: hasReviewed,
        dispute: dispute,
        isVendorPossiblyAwol: isVendorPossiblyAwol,
        priceLastProposedByCurrentUser: priceLastProposedByCurrentUser,
        cancelledByCurrentUser: cancelledByCurrentUser,
        startAgreementReinitiated: startAgreementReinitiated,
      ),
    );
  }
}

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
    required this.isCurrentUserCustomer,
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
  final bool isCurrentUserCustomer;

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
      isCurrentUserCustomer: json['isCurrentUserCustomer'],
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
    required this.cancelledByCurrentUser,
    this.startAgreed,
    required this.startAgreementReinitiated,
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
  final bool cancelledByCurrentUser;
  final bool? startAgreed;
  final bool startAgreementReinitiated;

  factory CustomerOrderDetails.fromJson(Map<String, dynamic> json) {
    return CustomerOrderDetails(
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      vendorAverageRating: (json['vendorAverageRating'] as num?)?.toDouble(),
      vendorReviewCount: json['vendorReviewCount'],
      customerAddress: json['customerAddress'],
      price: json['price'],
      priceAgreed: json['priceAgreed'],
      priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
      cancelledByCurrentUser: json['cancelledByCurrentUser'],
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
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
      startAgreed: details.startAgreed,
      startAgreementReinitiated: details.startAgreementReinitiated,
      priceLastProposedByCurrentUser: details.priceLastProposedByCurrentUser,
      cancelledByCurrentUser: details.cancelledByCurrentUser,
    );
  }
}

class OrderDetails {
  OrderDetails(
      {required this.id,
      required this.otherPartyName,
      required this.otherPartyPhotoFileUri,
      this.price,
      required this.serviceAction,
      required this.createdOn,
      required this.statusDateChanged,
      required this.status,
      required this.postId,
      required this.isCurrentUserCustomer,
      required this.onHold,
      required this.extraDetails,
      required this.hasExtra,
      this.allFieldsEmpty = false});

  final String id;
  final String otherPartyName;
  final String? otherPartyPhotoFileUri;
  final num? price;
  final String serviceAction;
  final DateTime createdOn;
  final DateTime statusDateChanged;
  final RegularOrderStatus status;
  final int? postId;
  final bool isCurrentUserCustomer;
  final bool onHold;
  final OrderExtraDetails? extraDetails;
  final bool hasExtra;
  final bool allFieldsEmpty;

  factory OrderDetails.fromJson(Map<String, dynamic> json,
      {required bool hasExtra}) {
    return OrderDetails(
      id: json['id'],
      otherPartyName: json['otherPartyName'],
      otherPartyPhotoFileUri: json['otherPartyPhotoFileUri'],
      price: json['price'],
      serviceAction: json['serviceAction'],
      createdOn: DateTime.parse(json['createdOn']),
      statusDateChanged: DateTime.parse(json['statusDateChanged']),
      status: RegularOrderStatus.parse(json['status']),
      postId: json['postId'] != null
          ? int.tryParse(json['postId'].toString())
          : null,
      isCurrentUserCustomer: json['isCurrentUserCustomer'],
      onHold: json['onHold'],
      hasExtra: hasExtra,
      extraDetails: hasExtra ? OrderExtraDetails.fromJson(json) : null,
    );
  }

  OrderDetails copyWith({
    String? id,
    String? vendorName,
    String? vendorPhotoFileUri,
    num? price,
    String? serviceAction,
    DateTime? createdOn,
    DateTime? statusDateChanged,
    RegularOrderStatus? status,
    String? reference,
    int? postId,
    bool? isCurrentUserCustomer,
    bool? onHold,
    bool? hasExtra,
    bool? allFieldsEmpty,
    OrderExtraDetails? extraDetails,
  }) {
    return OrderDetails(
      id: id ?? this.id,
      otherPartyName: vendorName ?? otherPartyName,
      price: price ?? this.price,
      otherPartyPhotoFileUri: vendorPhotoFileUri ?? otherPartyPhotoFileUri,
      serviceAction: serviceAction ?? this.serviceAction,
      createdOn: createdOn ?? this.createdOn,
      statusDateChanged: statusDateChanged ?? this.statusDateChanged,
      status: status ?? this.status,
      postId: postId ?? this.postId,
      isCurrentUserCustomer: isCurrentUserCustomer ?? this.isCurrentUserCustomer,
      onHold: onHold ?? this.onHold,
      extraDetails: extraDetails ?? this.extraDetails,
      hasExtra: hasExtra ?? this.hasExtra,
      allFieldsEmpty: allFieldsEmpty ?? this.allFieldsEmpty,
    );
  }
}

class OrderExtraDetails {
  OrderExtraDetails(
      {required this.requestMessage,
      required this.vendorAverageRating,
      required this.vendorReviewCount,
      required this.customerAddress,
      required this.reference,
      required this.acceptedDate,
      required this.completedDate,
      required this.fileUris,
      required this.price,
      required this.priceAgreed,
      required this.hasReviewed,
      required this.isVendorPossiblyAwol,
      required this.priceLastProposedByCurrentUser,
      required this.cancelledByCurrentUser,
      required this.startAgreementReinitiated,
      required this.status,
      this.startAgreed,
      this.dispute,
      this.serviceName});

  final String? serviceName;
  final String? requestMessage;
  final double? vendorAverageRating;
  final int? vendorReviewCount;
  final String customerAddress;
  final String reference;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final List<String> fileUris;
  final num? price;
  final bool priceAgreed;
  final Dispute? dispute;
  final bool isVendorPossiblyAwol;
  final bool hasReviewed;
  final bool priceLastProposedByCurrentUser;
  final bool cancelledByCurrentUser;
  final bool? startAgreed;
  final bool startAgreementReinitiated;
  final RegularOrderStatus status;

  factory OrderExtraDetails.fromJson(Map<String, dynamic> json) {
    return OrderExtraDetails(
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      vendorAverageRating: double.tryParse('${json['vendorAverageRating']}'),
      vendorReviewCount: json['vendorReviewCount'],
      customerAddress: json['customerAddress'],
      reference: json['reference'],
      price: json['price'],
      priceAgreed: json['priceAgreed'],
      priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
      cancelledByCurrentUser: json['cancelledByCurrentUser'],
      startAgreed: json['startAgreed'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
      hasReviewed: json['hasReviewed'] ?? false,
      isVendorPossiblyAwol: json['isVendorPossiblyAwol'] ?? false,
      startAgreementReinitiated: json['startAgreementReinitiated'],
      acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      fileUris: (json['fileUris'] as List).cast<String>(),
      status: RegularOrderStatus.parse(json['status']),
    );
  }

  OrderExtraDetails copyWith({
    String? serviceName,
    String? requestMessage,
    double? vendorAverageRating,
    int? vendorReviewCount,
    String? customerAddress,
    String? reference,
    DateTime? acceptedDate,
    DateTime? completedDate,
    List<String>? fileUris,
    num? price,
    bool? priceAgreed,
    Dispute? dispute,
    bool? isVendorPossiblyAwol,
    bool? priceLastProposedByCurrentUser,
    bool? cancelledByCurrentUser,
    bool? startAgreed,
    bool? startAgreementReinitiated,
    RegularOrderStatus? status,
    bool? hasReviewed,
  }) {
    return OrderExtraDetails(
      serviceName: serviceName ?? this.serviceName,
      requestMessage: requestMessage ?? this.requestMessage,
      vendorAverageRating: vendorAverageRating ?? this.vendorAverageRating,
      vendorReviewCount: vendorReviewCount ?? this.vendorReviewCount,
      customerAddress: customerAddress ?? this.customerAddress,
      reference: reference ?? this.reference,
      acceptedDate: acceptedDate ?? this.acceptedDate,
      completedDate: completedDate ?? this.completedDate,
      fileUris: fileUris ?? this.fileUris,
      price: price ?? this.price,
      startAgreed: startAgreed ?? this.startAgreed,
      priceAgreed: priceAgreed ?? this.priceAgreed,
      dispute: dispute ?? this.dispute,
      isVendorPossiblyAwol: isVendorPossiblyAwol ?? this.isVendorPossiblyAwol,
      priceLastProposedByCurrentUser:
          priceLastProposedByCurrentUser ?? this.priceLastProposedByCurrentUser,
      cancelledByCurrentUser:
          cancelledByCurrentUser ?? this.cancelledByCurrentUser,
      startAgreementReinitiated:
          startAgreementReinitiated ?? this.startAgreementReinitiated,
      status: status ?? this.status,
      hasReviewed: hasReviewed ?? this.hasReviewed,
    );
  }

  OrderExtraDetails merge(OrderExtraDetails details) {
    return OrderExtraDetails(
      serviceName: details.serviceName,
      requestMessage: details.requestMessage,
      vendorAverageRating: details.vendorAverageRating,
      vendorReviewCount: details.vendorReviewCount,
      customerAddress: details.customerAddress,
      reference: details.reference,
      acceptedDate: details.acceptedDate,
      completedDate: details.completedDate,
      fileUris: details.fileUris,
      price: details.price,
      priceAgreed: details.priceAgreed,
      startAgreed: details.startAgreed,
      hasReviewed: details.hasReviewed,
      dispute: details.dispute,
      isVendorPossiblyAwol: details.isVendorPossiblyAwol,
      startAgreementReinitiated: details.startAgreementReinitiated,
      priceLastProposedByCurrentUser: details.priceLastProposedByCurrentUser,
      cancelledByCurrentUser: details.cancelledByCurrentUser,
      status: details.status,
    );
  }
}

class Dispute {
  const Dispute({
    required this.status,
    required this.createdById,
    this.outcome,
    this.adminNotes
  });

  final DisputeStatus status;
  final String createdById;
  final DisputeOutcome? outcome;
  final String? adminNotes;

  factory Dispute.fromJson(Map<String, dynamic> json) {
    return Dispute(
      status: DisputeStatus.parse(json['status']),
      createdById: json['createdById'],
      outcome: json['outcome'] == null
          ? null
          : DisputeOutcome.parse(json['outcome']),
      adminNotes: json['adminNotes'],
    );
  }
}

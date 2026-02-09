import '../enums.dart';
import '../network/api_services/dispute.dart';
import '../../utils/date_time_utils.dart';

class RegularOrder {
  const RegularOrder({
    required this.id,
    required this.otherPartyName,
    required this.otherPartyPhotoFileUri,
    required this.priceLastProposedByCurrentUser,
    this.price,
    required this.serviceAction,
    required this.createdOn,
    required this.statusDateChanged,
    required this.status,
    required this.postId,
    required this.isCurrentUserCustomer,
    required this.onHold,
    this.priceAgreed,
    this.startAgreementReinitiated,
  });

  final String id;
  final String otherPartyName;
  final String? otherPartyPhotoFileUri;
  final num? price;
  final bool priceLastProposedByCurrentUser;
  final String serviceAction;
  final DateTime createdOn;
  final DateTime statusDateChanged;
  final RegularOrderStatus status;
  final int? postId;
  final bool isCurrentUserCustomer;
  final bool onHold;
  final bool? priceAgreed;
  final bool? startAgreementReinitiated;

  factory RegularOrder.fromJson(Map<String, dynamic> json) {
    return RegularOrder(
      id: json['id'] ?? '',
      otherPartyName: json['otherPartyName'],
      otherPartyPhotoFileUri: json['otherPartyPhotoFileUri'],
      price: json['price'],
      priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
      serviceAction: json['serviceAction'],
      createdOn: parseUtcSafe(json['createdOn']).toLocal(),
      statusDateChanged: parseUtcSafe(json['statusDateChanged']).toLocal(),
      status: RegularOrderStatus.parse(json['status']),
      postId: json['postId'],
      isCurrentUserCustomer: json['isCurrentUserCustomer'] ?? false,
      onHold: json['onHold'] ?? false,
      priceAgreed: json['priceAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
    );
  }

  factory RegularOrder.fromPartialJson(Map<String, dynamic> json) {
    final createdOn = parseUtcSafe(json['createdOn']).toLocal();
    return RegularOrder(
      id: json['id'],
      otherPartyName: json['otherPartyName'],
      otherPartyPhotoFileUri: json['otherPartyPhotoFileUri'],
      priceLastProposedByCurrentUser:
          json['priceLastProposedByCurrentUser'] ?? false,

      /// Not available at this point
      price: json['price'],
      serviceAction: json['serviceAction'],
      createdOn: createdOn,

      /// Not available at this point
      statusDateChanged: createdOn,
      status: RegularOrderStatus.$Created,

      /// Will never have value because order is not a post.
      postId: null,

      /// Order certainly belongs to this user.
      isCurrentUserCustomer: true,

      /// Not available at this point
      onHold: false,
      priceAgreed: json['priceAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
    );
  }

  RegularOrder copyWith({
    String? id,
    String? vendorName,
    String? vendorPhotoFileUri,
    num? price,
    bool? priceLastProposedByCurrentUser,
    String? serviceAction,
    DateTime? createdOn,
    DateTime? statusDateChanged,
    RegularOrderStatus? status,
    String? reference,
    int? postId,
    bool? isCurrentUserCustomer,
    bool? onHold,
    bool? priceAgreed,
    bool? startAgreementReinitiated,
  }) {
    return RegularOrder(
      id: id ?? this.id,
      otherPartyName: vendorName ?? otherPartyName,
      price: price ?? this.price,
      priceLastProposedByCurrentUser:
          priceLastProposedByCurrentUser ?? this.priceLastProposedByCurrentUser,
      otherPartyPhotoFileUri: vendorPhotoFileUri ?? otherPartyPhotoFileUri,
      serviceAction: serviceAction ?? this.serviceAction,
      createdOn: createdOn ?? this.createdOn,
      statusDateChanged: statusDateChanged ?? this.statusDateChanged,
      status: status ?? this.status,
      postId: postId ?? this.postId,
      isCurrentUserCustomer:
          isCurrentUserCustomer ?? this.isCurrentUserCustomer,
      onHold: onHold ?? this.onHold,
      priceAgreed: priceAgreed ?? this.priceAgreed,
      startAgreementReinitiated: startAgreementReinitiated ?? this.startAgreementReinitiated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'otherPartyName': otherPartyName,
      'otherPartyPhotoFileUri': otherPartyPhotoFileUri,
      'price': price,
      'serviceAction': serviceAction,
      'createdOn': createdOn.toIso8601String(),
      'statusDateChanged': statusDateChanged.toIso8601String(),
      'status': status.label,
      'postId': postId,
      'isCurrentUserCustomer': isCurrentUserCustomer,
      'onHold': onHold,
    };
  }
}

class CustomerOrderDetails {
  const CustomerOrderDetails({
    required this.requestMessage,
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
    required this.order,
    this.startAgreed,
    this.startedDate,
    this.startDate,
    this.dispute,
    this.serviceName,
    this.phoneNumber,
    this.serviceAgentNoun,
    this.vendorUserId,
    this.vendorServiceId,
    this.priceItems,
    this.negotiationFinalized,
    this.lastNegotiatedByUserId,
    this.serviceMayRequireMaterialCost,
    this.requiresMaterialCost,
    this.materialCostRequestedAmount,
    this.materialCostDisbursedAmount,
    this.maximumMaterialCostValue,
  });

  final String? serviceName;
  final String? requestMessage;
  final double? vendorAverageRating;
  final int? vendorReviewCount;
  final String customerAddress;
  final String reference;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final DateTime? startedDate;
  final DateTime? startDate;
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
  final RegularOrder? order;
  final String? phoneNumber;
  final String? serviceAgentNoun;
  final String? vendorUserId;
  final String? vendorServiceId;
  final List<Map<String, dynamic>>? priceItems;
  final bool? negotiationFinalized;
  final String? lastNegotiatedByUserId;
  final bool? serviceMayRequireMaterialCost;
  final bool? requiresMaterialCost;
  final num? materialCostRequestedAmount;
  final num? materialCostDisbursedAmount;
  final num? maximumMaterialCostValue;

  factory CustomerOrderDetails.fromJson(
      Map<String, dynamic> json, bool hasExtra) {
    return CustomerOrderDetails(
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      vendorAverageRating: double.tryParse('${json['vendorAverageRating']}'),
      vendorReviewCount: json['vendorReviewCount'],
      customerAddress: json['customerAddress'] ?? '',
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
      acceptedDate: parseUtcNullable(json['acceptedDate']),
      completedDate: parseUtcNullable(json['completedDate']),
      startedDate: parseUtcNullable(json['startedDate']),
      startDate: parseUtcNullable(json['startDate']),
      fileUris: (json['fileUris'] as List).cast<String>(),
      status: RegularOrderStatus.parse(json['status']),
      order: hasExtra ? RegularOrder.fromJson(json) : null,
      phoneNumber: json['phoneNumber'],
      serviceAgentNoun: json['serviceAgentNoun'],
      vendorUserId: json['vendorUserId'],
      vendorServiceId: json['vendorServiceId'],
      priceItems: json['priceItems'] != null
          ? (json['priceItems'] as List)
              .map((item) => item as Map<String, dynamic>)
              .toList()
          : null,
      negotiationFinalized: json['negotiationFinalized'],
      lastNegotiatedByUserId: json['lastNegotiatedByUserId'],
      serviceMayRequireMaterialCost: json['serviceMayRequireMaterialCost'],
      requiresMaterialCost: json['requiresMaterialCost'],
      materialCostRequestedAmount: json['materialCostRequestedAmount'],
      materialCostDisbursedAmount: json['materialCostDisbursedAmount'],
      maximumMaterialCostValue: json['maximumMaterialCostValue'],
    );
  }

  CustomerOrderDetails copyWith({
    String? serviceName,
    String? requestMessage,
    double? vendorAverageRating,
    int? vendorReviewCount,
    String? customerAddress,
    String? reference,
    DateTime? acceptedDate,
    DateTime? completedDate,
    DateTime? startedDate,
    DateTime? startDate,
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
    RegularOrder? order,
    String? phoneNumber,
    String? serviceAgentNoun,
    String? vendorUserId,
    String? vendorServiceId,
    List<Map<String, dynamic>>? priceItems,
    bool? negotiationinalized,
    String? lastNegotiatedByUserId,
    bool? serviceMayRequireMaterialCost,
    bool? requiresMaterialCost,
    num? materialCostRequestedAmount,
    num? materialCostDisbursedAmount,
    num? maximumMaterialCostValue,
  }) {
    return CustomerOrderDetails(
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
      order: order ?? this.order,
      startedDate: startedDate ?? this.startedDate,
      startDate: startDate ?? this.startDate,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      serviceAgentNoun: serviceAgentNoun ?? this.serviceAgentNoun,
      vendorUserId: vendorUserId ?? this.vendorUserId,
      vendorServiceId: vendorServiceId ?? this.vendorServiceId,
      priceItems: priceItems ?? this.priceItems,
      negotiationFinalized:
          negotiationFinalized ?? this.negotiationFinalized,
      lastNegotiatedByUserId:
          lastNegotiatedByUserId ?? this.lastNegotiatedByUserId,
      serviceMayRequireMaterialCost:
          serviceMayRequireMaterialCost ?? this.serviceMayRequireMaterialCost,
      requiresMaterialCost: requiresMaterialCost ?? this.requiresMaterialCost,
      materialCostRequestedAmount:
          materialCostRequestedAmount ?? this.materialCostRequestedAmount,
      materialCostDisbursedAmount:
          materialCostDisbursedAmount ?? this.materialCostDisbursedAmount,
      maximumMaterialCostValue:
          maximumMaterialCostValue ?? this.maximumMaterialCostValue,
    );
  }

  CustomerOrderDetails merge(CustomerOrderDetails details) {
    return CustomerOrderDetails(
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
      order: details.order,
      startedDate: details.startedDate,
      startDate: details.startDate,
      phoneNumber: details.phoneNumber,
      serviceAgentNoun: details.serviceAgentNoun,
      vendorUserId: details.vendorUserId,
      vendorServiceId: details.vendorServiceId,
      priceItems: details.priceItems,
      negotiationFinalized: details.negotiationFinalized,
      lastNegotiatedByUserId: details.lastNegotiatedByUserId,
      serviceMayRequireMaterialCost: details.serviceMayRequireMaterialCost,
      requiresMaterialCost: details.requiresMaterialCost,
      materialCostRequestedAmount: details.materialCostRequestedAmount,
      materialCostDisbursedAmount: details.materialCostDisbursedAmount,
      maximumMaterialCostValue: details.maximumMaterialCostValue,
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
    required this.order,
    this.phoneNumber,
    this.vendorServiceId,
    this.priceItems,
    this.negotiationFinalized,
    this.lastNegotiatedByUserId,
    this.serviceMayRequireMaterialCost,
    this.requiresMaterialCost,
    this.materialCostRequestedAmount,
    this.materialCostDisbursedAmount,
    this.maximumMaterialCostValue,
    this.commissionAmount,
    this.transactionFee,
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
  final num? amount;
  final RegularOrder? order;
  final String? phoneNumber;
  final String? vendorServiceId;
  final List<Map<String, dynamic>>? priceItems;
  final bool? negotiationFinalized;
  final String? lastNegotiatedByUserId;
  final bool? serviceMayRequireMaterialCost;
  final bool? requiresMaterialCost;
  final num? materialCostRequestedAmount;
  final num? materialCostDisbursedAmount;
  final num? maximumMaterialCostValue;
  final num? commissionAmount;
  final num? transactionFee;

  factory VendorOrderDetails.fromJson(
    Map<String, dynamic> json,
    bool hasExtra,
  ) {
    return VendorOrderDetails(
      reference: json['reference'],
      serviceName: json['serviceName'],
      requestMessage: json['requestMessage'],
      customerAddress: json['customerAddress'],
      vendorWillBeLate: json['vendorWillBeLate'],
      status: RegularOrderStatus.parse(json['status']),
      acceptedDate: parseUtcNullable(json['acceptedDate']),
      completedDate: parseUtcNullable(json['completedDate']),
      paymentDate: parseUtcNullable(json['paymentDate']),
      startedDate: parseUtcNullable(json['startedDate']),
      vendorMovementDeadline: parseUtcNullable(json['vendorMovementDeadline']),
      price: json['price'],
      priceAgreed: json['priceAgreed'],
      priceLastProposedByCurrentUser: json['priceLastProposedByCurrentUser'],
      startAgreed: json['startAgreed'],
      startAgreementReinitiated: json['startAgreementReinitiated'],
      cancelledByCurrentUser: json['cancelledByCurrentUser'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
      fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
      amount: json['amount'],
      order: hasExtra ? RegularOrder.fromJson(json) : null,
      phoneNumber: json['phoneNumber'],
      vendorServiceId: json['vendorServiceId'],
      priceItems: json['priceItems'] != null
          ? (json['priceItems'] as List)
              .map((item) => item as Map<String, dynamic>)
              .toList()
          : null,
      negotiationFinalized: json['negotiationFinalized'],
      lastNegotiatedByUserId: json['lastNegotiatedByUserId'],
      serviceMayRequireMaterialCost: json['serviceMayRequireMaterialCost'],
      requiresMaterialCost: json['requiresMaterialCost'],
      materialCostRequestedAmount: json['materialCostRequestedAmount'],
      materialCostDisbursedAmount: json['materialCostDisbursedAmount'],
      maximumMaterialCostValue: json['maximumMaterialCostValue'],
      commissionAmount: json['commissionAmount'],
      transactionFee: json['transactionFee'],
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
    RegularOrder? order,
    String? phoneNumber,
    String? vendorServiceId,
    List<Map<String, dynamic>>? priceItems,
    bool? negotiationFinalized,
    String? lastNegotiatedByUserId,
    bool? serviceMayRequireMaterialCost,
    bool? requiresMaterialCost,
    num? materialCostRequestedAmount,
    num? materialCostDisbursedAmount,
    num? maximumMaterialCostValue,
    num? commissionAmount,
    num? transactionFee,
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
      order: order ?? this.order,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      vendorServiceId: vendorServiceId ?? this.vendorServiceId,
      priceItems: priceItems ?? this.priceItems,
      negotiationFinalized:
          negotiationFinalized ?? this.negotiationFinalized,
      lastNegotiatedByUserId:
          lastNegotiatedByUserId ?? this.lastNegotiatedByUserId,
      serviceMayRequireMaterialCost:
          serviceMayRequireMaterialCost ?? this.serviceMayRequireMaterialCost,
      requiresMaterialCost: requiresMaterialCost ?? this.requiresMaterialCost,
      materialCostRequestedAmount:
          materialCostRequestedAmount ?? this.materialCostRequestedAmount,
      materialCostDisbursedAmount:
          materialCostDisbursedAmount ?? this.materialCostDisbursedAmount,
      maximumMaterialCostValue:
          maximumMaterialCostValue ?? this.maximumMaterialCostValue,
      commissionAmount: commissionAmount ?? this.commissionAmount,
      transactionFee: transactionFee ?? this.transactionFee,
    );
  }
}

class Dispute {
  const Dispute({
    required this.status,
    required this.createdById,
    this.outcome,
    this.adminNotes,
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

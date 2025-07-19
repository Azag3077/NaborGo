import '../enums.dart';
import 'customer_orders.dart';

class InterestedHelper {
  const InterestedHelper({
    required this.id,
    required this.name,
    required this.photoFileUri,
    required this.distanceAwayInMetres,
    required this.address,
    required this.response,
    required this.price,
    required this.averageRating,
    required this.reviewCount,
    required this.completedJobCount,
    required this.userId,
    required this.createdOn,
  });

  final int id;
  final String? response;
  final double price;
  final double? averageRating;
  final int? reviewCount;
  final int completedJobCount;
  final num distanceAwayInMetres;
  final String address;
  final String userId;
  final DateTime createdOn;
  final String name;
  final String photoFileUri;

  factory InterestedHelper.fromJson(Map<String, dynamic> json) {
    return InterestedHelper(
      id: json['id'],
      response: json['response'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      address: json['address'],
      price: (json['price'] as num).toDouble(),
      userId: json['userId'],
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'],
      completedJobCount: json['completedJobCount'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      name: json['name'],
      photoFileUri: json['photoFileUri'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'response': response,
      'price': price,
      'userId': userId,
      'address': address,
      'distanceAwayInMetres': distanceAwayInMetres,
      'createdOn': createdOn.toIso8601String(),
      'name': name,
      'photoFileUri': photoFileUri,
    };
  }
}

class AcceptedVendorProfile {
  const AcceptedVendorProfile({
    required this.id,
    required this.vendorName,
    required this.vendorPhotoFileUri,
    this.vendorAverageRating,
    required this.createdOn,
    required this.acceptedDate,
    this.completedDate,
    required this.status,
    required this.price,
    required this.customerAddress,
    required this.statusDateChanged,
    required this.reference,
    required this.dispute,
  });

  final String id;
  final String vendorName;
  final String? vendorPhotoFileUri;
  final double? vendorAverageRating;
  final DateTime createdOn;
  final DateTime acceptedDate;
  final DateTime? completedDate;
  final RegularOrderStatus status;
  final num price;
  final String? customerAddress;
  final DateTime statusDateChanged;
  final String reference;
  final Dispute? dispute;

  factory AcceptedVendorProfile.fromJson(Map<String, dynamic> json) {
    return AcceptedVendorProfile(
      id: json['id'],
      vendorName: json['vendorName'],
      vendorPhotoFileUri: json['vendorPhotoFileUri'],
      vendorAverageRating: (json['vendorAverageRating'] as num?)?.toDouble(),
      customerAddress: json['customerAddress'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      acceptedDate: DateTime.parse(json['acceptedDate'] + 'Z').toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      statusDateChanged:
          DateTime.parse(json['statusDateChanged'] + 'Z').toUtc(),
      status: RegularOrderStatus.parse(json['status']),
      price: json['price'],
      reference: json['reference'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
    );
  }
}

class Minimal {
  const Minimal({
    required this.id,
    this.vendorAverageRating,
    this.customerAddress,
    this.content,
    required this.acceptedDate,
    required this.fileUris,
  });

  final String id;
  final double? vendorAverageRating;
  final String? customerAddress;
  final String? content;
  final DateTime acceptedDate;
  final List<String> fileUris;

  factory Minimal.fromJson(Map<String, dynamic> json) {
    return Minimal(
      id: json['id'],
      vendorAverageRating: json['vendorAverageRating'],
      customerAddress: json['customerAddress'],
      acceptedDate: DateTime.parse(json['acceptedDate'] + 'Z').toUtc(),
      content: json['content'],
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }
}

class CustomerOffers {
  const CustomerOffers({
    this.customerAddress,
    required this.hasReviewed,
    this.interestedHelpers,
    this.vendor,
    this.minimal,
  });

  final String? customerAddress;
  final List<InterestedHelper>? interestedHelpers;
  final AcceptedVendorProfile? vendor;
  final bool hasReviewed;
  final Minimal? minimal;

  factory CustomerOffers.fromJson(
    Map<String, dynamic> json,
    bool useAddressEndpoint,
    bool useMinimal,
  ) {
    return CustomerOffers(
      customerAddress: json['customerAddress'],
      hasReviewed: json['hasReviewed'] ?? false,
      interestedHelpers: (json['offers'] as List?)
          ?.map((x) => InterestedHelper.fromJson(x))
          .toList(),
      vendor: useMinimal || useAddressEndpoint
          ? null
          : AcceptedVendorProfile.fromJson(json),
      minimal: useMinimal ? Minimal.fromJson(json) : null,
    );
  }

  CustomerOffers copyWith({
    String? customerAddress,
    List<InterestedHelper>? interestedHelpers,
    bool? hasReviewed,
  }) {
    return CustomerOffers(
      customerAddress: customerAddress ?? this.customerAddress,
      hasReviewed: hasReviewed ?? this.hasReviewed,
      interestedHelpers: interestedHelpers ?? this.interestedHelpers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerAddress': customerAddress,
      'interestedHelpers': interestedHelpers?.map((x) => x.toJson()).toList(),
    };
  }
}

class PostOrderDetails {
  const PostOrderDetails({
    required this.id,
    required this.title,
    required this.content,
    required this.createdOn,
    required this.fileUris,
    required this.status,
    this.customerAddress,
    this.interestedHelpers,
    this.extraDetails,
  });

  final int id;
  final String title;
  final String? content;
  final DateTime createdOn;
  final List<String> fileUris;
  final RegularOrderStatus status;
  final String? customerAddress;
  final List<InterestedHelper>? interestedHelpers;
  final VendorPostDetails? extraDetails;

  PostOrderDetails copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdOn,
    List<String>? fileUris,
    RegularOrderStatus? status,
    String? customerAddress,
    List<InterestedHelper>? interestedHelpers,
    VendorPostDetails? extraDetails,
  }) {
    return PostOrderDetails(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdOn: createdOn ?? this.createdOn,
      fileUris: fileUris ?? this.fileUris,
      status: status ?? this.status,
      customerAddress: customerAddress ?? this.customerAddress,
      interestedHelpers: interestedHelpers ?? this.interestedHelpers,
      extraDetails: extraDetails ?? this.extraDetails,
    );
  }
}

class VendorPostOrderDetails {
  const VendorPostOrderDetails({
    required this.id,
    required this.title,
    required this.content,
    required this.createdOn,
    required this.fileUris,
    required this.status,
    this.customerAddress,
    this.extraDetails,
  });

  final int id;
  final String title;
  final String? content;
  final DateTime createdOn;
  final List<String> fileUris;
  final RegularOrderStatus status;
  final String? customerAddress;
  final VendorPostOrderExtraDetails? extraDetails;

  VendorPostOrderDetails copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdOn,
    List<String>? fileUris,
    RegularOrderStatus? status,
    String? customerAddress,
    VendorPostOrderExtraDetails? extraDetails,
  }) {
    return VendorPostOrderDetails(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdOn: createdOn ?? this.createdOn,
      fileUris: fileUris ?? this.fileUris,
      status: status ?? this.status,
      customerAddress: customerAddress ?? this.customerAddress,
      extraDetails: extraDetails ?? this.extraDetails,
    );
  }
}

class PostOrderOffers {
  const PostOrderOffers({
    this.address,
    this.interestedHelpers,
  });

  final String? address;
  final List<InterestedHelper>? interestedHelpers;

  factory PostOrderOffers.fromJson(Map<String, dynamic> json) {
    return PostOrderOffers(
      address: json['address'],
      interestedHelpers: (json['offers'] as List?)
          ?.map((x) => InterestedHelper.fromJson(x))
          .toList(),
    );
  }

  PostOrderOffers copyWith({
    String? address,
    List<InterestedHelper>? interestedHelpers,
  }) {
    return PostOrderOffers(
      address: address ?? this.address,
      interestedHelpers: interestedHelpers ?? this.interestedHelpers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      'interestedHelpers': interestedHelpers?.map((x) => x.toJson()).toList(),
    };
  }
}

class VendorPostDetails {
  const VendorPostDetails(
      {required this.id,
      required this.vendorName,
      this.vendorPhotoFileUri,
      required this.vendorAverageRating,
      required this.customerAddress,
      required this.createdOn,
      required this.acceptedDate,
      this.completedDate,
      required this.status,
      this.price,
      required this.hasReviewed,
      required this.statusDateChanged,
      required this.reference,
      this.dispute,
      this.content});

  final String id;
  final String vendorName;
  final String? vendorPhotoFileUri;
  final double? vendorAverageRating;
  final String? customerAddress;
  final DateTime createdOn;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final RegularOrderStatus status;
  final num? price;
  final bool hasReviewed;
  final DateTime? statusDateChanged;
  final String reference;
  final Dispute? dispute;
  final String? content;

  factory VendorPostDetails.fromJson(Map<String, dynamic> json) {
    return VendorPostDetails(
      id: json['id'],
      vendorName: json['vendorName'],
      vendorPhotoFileUri: json['vendorPhotoFileUri'],
      vendorAverageRating: (json['vendorAverageRating'] as num?)?.toDouble(),
      customerAddress: json['customerAddress'],
      content: json['content'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
      acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      status: RegularOrderStatus.parse(json['status']),
      price: json['price'],
      hasReviewed: json['hasReviewed'],
      statusDateChanged:
          DateTime.tryParse(json['statusDateChanged'] + 'Z')?.toUtc(),
      reference: json['reference'],
      dispute:
          json['dispute'] != null ? Dispute.fromJson(json['dispute']) : null,
    );
  }
}

class VendorPostOrderExtraDetails {
  const VendorPostOrderExtraDetails({
    required this.id,
    required this.customerName,
    this.customerPhotoFileUri,
    required this.customerAverageRating,
    required this.customerAddress,
    required this.createdOn,
    required this.acceptedDate,
    this.completedDate,
    required this.status,
    this.price,
    this.distanceAwayInMetres,
    required this.fileUris,
    required this.reference,
    this.dispute,
  });

  final String id;
  final String customerName;
  final String? customerPhotoFileUri;
  final double? customerAverageRating;
  final String? customerAddress;
  final DateTime createdOn;
  final DateTime? acceptedDate;
  final DateTime? completedDate;
  final RegularOrderStatus status;
  final num? price;
  final num? distanceAwayInMetres;
  final List<String>? fileUris;
  final String reference;
  final Dispute? dispute;

  factory VendorPostOrderExtraDetails.fromJson(Map<String, dynamic> json) {
    return VendorPostOrderExtraDetails(
      id: json['id'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      customerAverageRating:
          (json['customerAverageRating'] as num?)?.toDouble(),
      customerAddress: json['customerAddress'],
      createdOn: DateTime.parse('${json['createdOn']}Z').toUtc(),
      acceptedDate: DateTime.tryParse('${json['acceptedDate']}Z')?.toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      status: RegularOrderStatus.parse(json['status']),
      price: json['price'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      fileUris: (json['fileUris'] as List).cast<String>(),
      reference: json['reference'],
      dispute:
          json['dispute'] != null ? Dispute.fromJson(json['dispute']) : null,
    );
  }
}

class PostOrderMinimalDetails {
  const PostOrderMinimalDetails({
    required this.id,
    required this.vendorAverageRating,
    required this.customerAddress,
    required this.reference,
    required this.content,
    required this.acceptedDate,
    required this.hasReviewed,
    this.dispute,
    required this.fileUris,
  });

  final String id;
  final double? vendorAverageRating;
  final String? customerAddress;
  final String reference;
  final String? content;
  final DateTime? acceptedDate;
  final bool hasReviewed;
  final Dispute? dispute;
  final List<String> fileUris;

  factory PostOrderMinimalDetails.fromJson(Map<String, dynamic> json) {
    return PostOrderMinimalDetails(
      id: json['id'],
      vendorAverageRating: (json['vendorAverageRating'] as num?)?.toDouble(),
      customerAddress: json['customerAddress'],
      reference: json['reference'],
      content: json['content'],
      acceptedDate: DateTime.parse('${json['acceptedDate']}Z').toUtc(),
      hasReviewed: json['hasReviewed'],
      fileUris: List<String>.from(json['fileUris']),
      dispute:
          json['dispute'] != null ? Dispute.fromJson(json['dispute']) : null,
    );
  }
}

class PostExtraDetailsOld {
  const PostExtraDetailsOld({
    this.customerAddress,
    required this.fileUris,
    this.details,
  });

  final String? customerAddress;
  final List<String> fileUris;
  final AcceptedTaskDetails? details;

  factory PostExtraDetailsOld.fromJson(
    Map<String, dynamic> json,
    bool useAddressEndpoint,
  ) {
    return PostExtraDetailsOld(
      customerAddress: json['customerAddress'],
      fileUris: (json['fileUris'] as List).cast<String>(),
      details: useAddressEndpoint ? null : AcceptedTaskDetails.fromJson(json),
    );
  }
}

class PostExtraDetailsOlds {
  const PostExtraDetailsOlds({
    this.customerAddress,
    required this.fileUris,
    this.details,
  });

  final String? customerAddress;
  final List<String> fileUris;
  final AcceptedTaskDetails? details;

  factory PostExtraDetailsOlds.fromJson(Map<String, dynamic> json) {
    return PostExtraDetailsOlds(
      customerAddress: json['customerAddress'],
      fileUris: (json['fileUris'] as List).cast<String>(),
      details: AcceptedTaskDetails.fromJson(json),
    );
  }
}

class PostAddressAndFiles {
  const PostAddressAndFiles({
    this.offer,
    this.customerAddress,
    required this.fileUris,
  });

  final Offer? offer;
  final List<String> fileUris;
  final String? customerAddress;

  factory PostAddressAndFiles.fromJson(Map<String, dynamic> json) {
    return PostAddressAndFiles(
      customerAddress: json['customerAddress'],
      offer: json['offer'] == null ? null : Offer.fromJson(json['offer']),
      fileUris: (json['fileUris'] as List).cast<String>(),
    );
  }
}

class Offer {
  const Offer({
    required this.id,
    required this.response,
    required this.price,
    required this.attachmentCount,
    required this.createdOn,
  });

  final int id;
  final String? response;
  final num price;
  final int attachmentCount;
  final DateTime createdOn;

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'],
      response: json['response'],
      price: json['price'],
      attachmentCount: json['attachmentCount'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
    );
  }
}

class AcceptedTaskDetails {
  const AcceptedTaskDetails({
    required this.id,
    required this.customerName,
    this.customerPhotoFileUri,
    this.customerAverageRating,
    this.customerAddress,
    required this.createdOn,
    required this.acceptedDate,
    this.completedDate,
    required this.status,
    required this.reference,
    required this.price,
    this.distanceAwayInMetres,
    this.dispute,
    this.fileUris = const [],
  });

  final String id;
  final String customerName;
  final String? customerPhotoFileUri;
  final double? customerAverageRating;
  final String? customerAddress;
  final DateTime createdOn;
  final DateTime acceptedDate;
  final DateTime? completedDate;
  final RegularOrderStatus status;
  final String reference;
  final num price;
  final num? distanceAwayInMetres;
  final Dispute? dispute;
  final List<String> fileUris;

  factory AcceptedTaskDetails.fromJson(Map<String, dynamic> json) {
    return AcceptedTaskDetails(
      id: json['id'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      customerAverageRating: json['customerAverageRating'],
      customerAddress: json['customerAddress'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      acceptedDate: DateTime.parse(json['acceptedDate'] + 'Z').toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      status: RegularOrderStatus.parse(json['status']),
      reference: json['reference'],
      price: json['price'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
      fileUris: List<String>.from(json['fileUris']),
    );
  }
}

class CustomerPostDetails {
  const CustomerPostDetails({
    required this.id,
    required this.customerName,
    this.customerPhotoFileUri,
    this.customerAverageRating,
    this.customerAddress,
    required this.createdOn,
    required this.acceptedDate,
    this.completedDate,
    required this.status,
    required this.reference,
    required this.price,
    this.distanceAwayInMetres,
    this.dispute,
    this.fileUris = const [],
  });

  final String id;
  final String customerName;
  final String? customerPhotoFileUri;
  final double? customerAverageRating;
  final String? customerAddress;
  final DateTime createdOn;
  final DateTime acceptedDate;
  final DateTime? completedDate;
  final RegularOrderStatus status;
  final String reference;
  final num price;
  final num? distanceAwayInMetres;
  final Dispute? dispute;
  final List<String> fileUris;

  factory CustomerPostDetails.fromJson(Map<String, dynamic> json) {
    return CustomerPostDetails(
      id: json['id'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      customerAverageRating: json['customerAverageRating'],
      customerAddress: json['customerAddress'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      acceptedDate: DateTime.parse(json['acceptedDate'] + 'Z').toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      status: RegularOrderStatus.parse(json['status']),
      reference: json['reference'],
      price: json['price'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
      fileUris: List<String>.from(json['fileUris']),
    );
  }

  CustomerPostDetails copyWith({
    String? id,
    String? customerName,
    String? customerPhotoFileUri,
    double? customerAverageRating,
    String? customerAddress,
    DateTime? createdOn,
    DateTime? acceptedDate,
    DateTime? completedDate,
    RegularOrderStatus? status,
    String? reference,
    num? price,
    num? distanceAwayInMetres,
    Dispute? dispute,
    List<String>? fileUris,
  }) {
    return CustomerPostDetails(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhotoFileUri: customerPhotoFileUri ?? this.customerPhotoFileUri,
      customerAverageRating:
          customerAverageRating ?? this.customerAverageRating,
      customerAddress: customerAddress ?? this.customerAddress,
      createdOn: createdOn ?? this.createdOn,
      acceptedDate: acceptedDate ?? this.acceptedDate,
      completedDate: completedDate ?? this.completedDate,
      status: status ?? this.status,
      reference: reference ?? this.reference,
      price: price ?? this.price,
      distanceAwayInMetres: distanceAwayInMetres ?? this.distanceAwayInMetres,
      dispute: dispute ?? this.dispute,
      fileUris: fileUris ?? this.fileUris,
    );
  }
}

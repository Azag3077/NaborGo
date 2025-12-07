import '../enums.dart';
import 'orders.dart';
import '../../utils/date_time_utils.dart';

class InterestedHelper {
  const InterestedHelper({
    required this.id,
    required this.name,
    required this.photoFileUri,
    required this.distanceAwayInMetres,
    required this.neighborhood,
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
  final String neighborhood;
  final String userId;
  final DateTime createdOn;
  final String name;
  final String photoFileUri;

  factory InterestedHelper.fromJson(Map<String, dynamic> json) {
    return InterestedHelper(
      id: json['id'],
      response: json['response'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      neighborhood: json['neighborhood'],
      price: (json['price'] as num).toDouble(),
      userId: json['userId'],
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'],
  completedJobCount: json['completedJobCount'],
  createdOn: parseUtcSafe(json['createdOn']),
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
      'neighborhood': neighborhood,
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
  createdOn: parseUtcSafe(json['createdOn']),
  acceptedDate: parseUtcSafe(json['acceptedDate']),
  completedDate: parseUtcNullable(json['completedDate']),
    statusDateChanged: parseUtcSafe(json['statusDateChanged']),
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
    final vendorRating = json['vendorAverageRating'];
    return Minimal(
      id: json['id'],
      vendorAverageRating: vendorRating == null ? null : (vendorRating as num).toDouble(),
      customerAddress: json['customerAddress'],
  acceptedDate: parseUtcSafe(json['acceptedDate']),
      content: json['content'],
  fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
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
    this.neighborhood,
    this.interestedHelpers,
    this.extraDetails,
  });

  final int id;
  final String title;
  final String? content;
  final DateTime createdOn;
  final List<String> fileUris;
  final RegularOrderStatus status;
  final String? neighborhood;
  final List<InterestedHelper>? interestedHelpers;
  final VendorPostDetails? extraDetails;

  PostOrderDetails copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdOn,
    List<String>? fileUris,
    RegularOrderStatus? status,
    String? neighborhood,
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
      neighborhood: neighborhood ?? this.neighborhood,
      interestedHelpers: interestedHelpers ?? this.interestedHelpers,
      extraDetails: extraDetails ?? this.extraDetails,
    );
  }
}

class PostOrderOffers {
  const PostOrderOffers({
    this.neighborhood,
    this.interestedHelpers,
  });

  final String? neighborhood;
  final List<InterestedHelper>? interestedHelpers;

  factory PostOrderOffers.fromJson(Map<String, dynamic> json) {
    return PostOrderOffers(
      neighborhood: json['neighborhood'],
      interestedHelpers: (json['offers'] as List?)
          ?.map((x) => InterestedHelper.fromJson(x))
          .toList(),
    );
  }

  PostOrderOffers copyWith({
    String? neighborhood,
    List<InterestedHelper>? interestedHelpers,
  }) {
    return PostOrderOffers(
      neighborhood: neighborhood ?? this.neighborhood,
      interestedHelpers: interestedHelpers ?? this.interestedHelpers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': neighborhood,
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
      this.vendorUserId,
      required this.createdOn,
      required this.acceptedDate,
      this.completedDate,
      required this.status,
      this.price,
      required this.hasReviewed,
      required this.statusDateChanged,
      required this.reference,
      this.dispute,
      this.content,
      this.vendorPhoneNumber});

  final String id;
  final String vendorName;
  final String? vendorPhotoFileUri;
  final double? vendorAverageRating;
  final String? customerAddress;
  final String? vendorUserId;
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
  final String? vendorPhoneNumber;

  factory VendorPostDetails.fromJson(Map<String, dynamic> json) {
    return VendorPostDetails(
      id: json['id'],
      vendorName: json['vendorName'],
      vendorPhotoFileUri: json['vendorPhotoFileUri'],
      vendorAverageRating: (json['vendorAverageRating'] as num?)?.toDouble(),
      customerAddress: json['customerAddress'],
      vendorUserId: json['vendorUserId'],
  content: json['content'],
  createdOn: parseUtcSafe(json['createdOn']),
  acceptedDate: parseUtcNullable(json['acceptedDate']),
  completedDate: parseUtcNullable(json['completedDate']),
      status: RegularOrderStatus.parse(json['status']),
      price: json['price'],
      hasReviewed: json['hasReviewed'],
    statusDateChanged: parseUtcNullable(json['statusDateChanged']),
      reference: json['reference'],
      dispute:
          json['dispute'] != null ? Dispute.fromJson(json['dispute']) : null,
      vendorPhoneNumber: json['vendorPhoneNumber'],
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
      createdOn: parseUtcSafe(json['createdOn']),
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
    final customerRating = json['customerAverageRating'];
    return AcceptedTaskDetails(
      id: json['id'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      customerAverageRating: customerRating == null ? null : (customerRating as num).toDouble(),
      customerAddress: json['customerAddress'],
  createdOn: parseUtcSafe(json['createdOn']),
  acceptedDate: parseUtcSafe(json['acceptedDate']),
  completedDate: parseUtcNullable(json['completedDate']),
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
    this.customerUserId,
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
  final String? customerUserId;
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
    final customerRating = json['customerAverageRating'];
    return CustomerPostDetails(
      id: json['id'],
      customerName: json['customerName'],
      customerPhotoFileUri: json['customerPhotoFileUri'],
      customerAverageRating: customerRating == null ? null : (customerRating as num).toDouble(),
      customerAddress: json['customerAddress'],
      customerUserId: json['customerUserId'],
  createdOn: parseUtcSafe(json['createdOn']),
  acceptedDate: parseUtcSafe(json['acceptedDate']),
  completedDate: parseUtcNullable(json['completedDate']),
      status: RegularOrderStatus.parse(json['status']),
      reference: json['reference'],
      price: json['price'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      dispute:
          json['dispute'] == null ? null : Dispute.fromJson(json['dispute']),
  fileUris: (json['fileUris'] as List?)?.cast<String>() ?? [],
    );
  }

  CustomerPostDetails copyWith({
    String? id,
    String? customerName,
    String? customerPhotoFileUri,
    double? customerAverageRating,
    String? customerAddress,
    String? customerUserId,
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
      customerUserId: customerUserId ?? this.customerUserId,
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

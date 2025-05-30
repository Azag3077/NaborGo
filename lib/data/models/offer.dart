import 'feed.dart';

class Offer {
  const Offer({
    required this.id,
    required this.name,
    required this.photoFileUri,
    required this.distanceAwayInMetres,
    this.address,
    required this.response,
    required this.price,
    required this.userId,
    required this.createdOn,
  });

  final int id;
  final String? response;
  final double price;
  final num distanceAwayInMetres;
  final String? address;
  final String userId;
  final DateTime createdOn;
  final String name;
  final String photoFileUri;

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'],
      response: json['response'],
      distanceAwayInMetres: json['distanceAwayInMetres'],
      address: json['address'],
      price: (json['price'] as num).toDouble(),
      userId: json['userId'],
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
  });

  final String id;
  final String vendorName;
  final String? vendorPhotoFileUri;
  final double? vendorAverageRating;
  final DateTime createdOn;
  final DateTime acceptedDate;
  final DateTime? completedDate;
  final FeedResponseStatus status;
  final num price;

  factory AcceptedVendorProfile.fromJson(Map<String, dynamic> json) {
    return AcceptedVendorProfile(
      id: json['id'],
      vendorName: json['vendorName'],
      vendorPhotoFileUri: json['vendorPhotoFileUri'],
      vendorAverageRating: json['vendorAverageRating'],
      createdOn: DateTime.parse(json['createdOn'] + 'Z').toUtc(),
      acceptedDate: DateTime.parse(json['acceptedDate'] + 'Z').toUtc(),
      completedDate: DateTime.tryParse('${json['completedDate']}Z')?.toUtc(),
      // status: FeedStatus.parse(json['status']),
      // status: TaskStatus.parse(json['status']),
      status: FeedResponseStatus.parse(json['status']),
      price: json['price'],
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
    this.offers,
    this.vendor,
    this.minimal,
  });

  final String? customerAddress;
  final List<Offer>? offers;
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
      offers: (json['offers'] as List?)?.map((x) => Offer.fromJson(x)).toList(),
      vendor: useMinimal || useAddressEndpoint
          ? null
          : AcceptedVendorProfile.fromJson(json),
      minimal: useMinimal ? Minimal.fromJson(json) : null,
    );
  }

  CustomerOffers copyWith({
    String? customerAddress,
    List<Offer>? offers,
    bool? hasReviewed,
  }) {
    return CustomerOffers(
      customerAddress: customerAddress ?? this.customerAddress,
      hasReviewed: hasReviewed ?? this.hasReviewed,
      offers: offers ?? this.offers,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerAddress': customerAddress,
      'offers': offers?.map((x) => x.toJson()).toList(),
    };
  }
}

class PostExtraDetails {
  const PostExtraDetails({
    this.customerAddress,
    required this.fileUris,
    this.details,
  });

  final String? customerAddress;
  final List<String> fileUris;
  final AcceptedTaskDetails? details;

  factory PostExtraDetails.fromJson(
    Map<String, dynamic> json,
    bool useAddressEndpoint,
  ) {
    return PostExtraDetails(
      customerAddress: json['customerAddress'],
      fileUris: (json['fileUris'] as List).cast<String>(),
      details: useAddressEndpoint ? null : AcceptedTaskDetails.fromJson(json),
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
    required this.price,
  });

  final String id;
  final String customerName;
  final String? customerPhotoFileUri;
  final double? customerAverageRating;
  final String? customerAddress;
  final DateTime createdOn;
  final DateTime acceptedDate;
  final DateTime? completedDate;
  final FeedResponseStatus status;
  final num price;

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
      status: FeedResponseStatus.parse(json['status']),
      price: json['price'],
    );
  }
}

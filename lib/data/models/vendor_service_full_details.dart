import 'vendor_profile.dart';

class VendorServiceFullDetails {
  VendorServiceFullDetails({
    required this.name,
    required this.description,
    required this.rating,
    required this.totalReviewCount,
    required this.photoUri,
    required this.completedJobCount,
    required this.vendor,
    required this.serviceAction,
    required this.fileUris,
  });

  final String name;
  final String description;
  final double rating;
  final int totalReviewCount;
  final String photoUri;
  final int completedJobCount;
  final Vendor vendor;
  final String serviceAction;
  final List<String> fileUris;

  factory VendorServiceFullDetails.fromJson(Map<String, dynamic> json) {
    return VendorServiceFullDetails(
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      totalReviewCount: json['totalReviewCount'] ?? 0,
      photoUri: json['photoUri'] ?? '',
      completedJobCount: json['completedJobCount'] ?? 0,
      vendor: Vendor.fromJson(json['vendor']),
      serviceAction: json['serviceAction'] ?? '',
      fileUris: (json['fileUris'] as List?)?.map((e) => e as String).toList() ?? [],
    );
  }
}

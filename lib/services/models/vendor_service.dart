class VendorServiceResponse {
  const VendorServiceResponse({
    this.totalCount = 0,
    this.services = const [],
  });

  final int totalCount;
  final List<VendorService> services;

  factory VendorServiceResponse.fromJson(Map<String, dynamic> json) {
    return VendorServiceResponse(
      totalCount: json['totalCount'],
      services: json['data']
          .map<VendorService>((json) => VendorService.fromJson(json))
          .toList(),
    );
  }
}

class VendorService {
  VendorService({
    required this.id,
    required this.name,
    required this.minutesToArrive,
    required this.vendorRating,
    required this.totalReviewCount,
    required this.photoUri,
    required this.completedJobCount,
  });

  final String id;
  final String name;
  final int minutesToArrive;
  final double? vendorRating;
  final int totalReviewCount;
  final String photoUri;
  final int completedJobCount;

  factory VendorService.fromJson(Map<String, dynamic> json) {
    return VendorService(
      id: json['vendorServiceId'],
      name: json['name'],
      minutesToArrive: json['minutesToArrive'],
      vendorRating: json['vendorRating'],
      totalReviewCount: json['totalReviewCount'],
      photoUri: json['photoUri'],
      completedJobCount: json['completedJobCount'],
    );
  }
}

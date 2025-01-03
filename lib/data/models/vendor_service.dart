class VendorServices {
  const VendorServices({
    this.totalCount = 0,
    this.services = const [],
  });

  final int totalCount;
  final List<VendorService> services;

  factory VendorServices.fromJson(Map<String, dynamic> json) {
    return VendorServices(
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
    this.minutesToArrive,
    required this.rating,
    required this.totalReviewCount,
    required this.photoUri,
    required this.completedJobCount,
  });

  final String id;
  final String name;
  final Duration? minutesToArrive;
  final double? rating;
  final int totalReviewCount;
  final String photoUri;
  final int completedJobCount;

  factory VendorService.fromJson(Map<String, dynamic> json) {
    final mta = json['minutesToArrive'];
    return VendorService(
      id: json['vendorServiceId'],
      name: json['name'],
      minutesToArrive: mta == null ? null : Duration(minutes: mta),
      rating: json['rating'],
      totalReviewCount: json['totalReviewCount'],
      photoUri: json['photoUri'],
      completedJobCount: json['completedJobCount'],
    );
  }
}

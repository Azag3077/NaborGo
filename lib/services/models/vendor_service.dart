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

  final int id;
  final String name;
  final int minutesToArrive;
  final int vendorRating;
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

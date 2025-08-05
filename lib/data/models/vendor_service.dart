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

class SuggestedVendors {
  const SuggestedVendors(
      {required this.serviceId,
      required this.vendors,
      required this.agentNoun});

  final int serviceId;
  final String agentNoun;
  final List<VendorService> vendors;

  factory SuggestedVendors.fromJson(Map<String, dynamic> json) {
    return SuggestedVendors(
      serviceId: json['serviceId'],
      agentNoun: json['agentNoun'],
      vendors: (json['vendors'] as List)
          .map((e) => VendorService.fromJson(e))
          .toList(),
    );
  }
}

class VendorUserService {
  const VendorUserService({
    required this.id,
    required this.name,
    required this.isActive,
  });

  final String id;
  final String name;
  final bool isActive;

  factory VendorUserService.fromJson(Map<String, dynamic> json) {
    return VendorUserService(
      id: json['id'],
      name: json['serviceName'],
      isActive: json['isActive'],
    );
  }

  VendorUserService copyWith({
    String? id,
    String? name,
    bool? isActive,
  }) {
    return VendorUserService(
      id: id ?? this.id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
    );
  }
}

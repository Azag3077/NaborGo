import 'dart:ui';

class VendorService {
  VendorService({
    required this.id,
    required this.name,
    this.minutesToArrive,
    required this.rating,
    required this.totalReviewCount,
    required this.photoUri,
    required this.completedJobCount,
    this.coordinatesUpdatedOn,
  });

  final String id;
  final String name;
  final Duration? minutesToArrive;
  final double? rating;
  final int totalReviewCount;
  final String photoUri;
  final int completedJobCount;
  final DateTime? coordinatesUpdatedOn;

  bool get isLocationVeryStale {
    if (coordinatesUpdatedOn == null) return false;
    return DateTime.now().difference(coordinatesUpdatedOn!) >=
        const Duration(hours: 24);
  }

  String? get locationAgeText {
    if (coordinatesUpdatedOn == null) return null;
    final diff = DateTime.now().difference(coordinatesUpdatedOn!);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} min${diff.inMinutes == 1 ? '' : 's'} ago';
    }
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    final days = diff.inDays;
    return '${days}d ago';
  }

  factory VendorService.fromJson(Map<String, dynamic> json) {
    final mta = json['minutesToArrive'];
    final rating = json['rating'];
    return VendorService(
      id: json['vendorServiceId'],
      name: json['name'],
      minutesToArrive: mta == null ? null : Duration(minutes: mta),
      rating: rating == null ? null : (rating as num).toDouble(),
      totalReviewCount: json['totalReviewCount'],
      photoUri: json['photoUri'],
      completedJobCount: json['completedJobCount'],
      coordinatesUpdatedOn:
          DateTime.tryParse(json['coordinatesUpdatedOn'] ?? ''),
    );
  }
}

class SuggestedVendors {
  const SuggestedVendors(
      {required this.serviceId,
      required this.vendors,
      required this.agentNoun,
      required this.agentNounPlural});

  final int serviceId;
  final String agentNoun;
  final String agentNounPlural;
  final List<VendorService> vendors;

  factory SuggestedVendors.fromJson(Map<String, dynamic> json) {
    return SuggestedVendors(
      serviceId: json['serviceId'],
      agentNoun: json['agentNoun'],
      agentNounPlural: json['agentNounPlural'] ?? json['agentNoun'] ?? '${json['agentNoun']}s',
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
    required this.description,
    required this.isActive,
  });

  final String id;
  final String name;
  final String? description;
  final bool isActive;

  factory VendorUserService.fromJson(Map<String, dynamic> json) {
    return VendorUserService(
      id: json['id'],
      name: json['serviceName'],
      description: json['description'],
      isActive: json['isActive'],
    );
  }

  VendorUserService copyWith({
    String? id,
    String? name,
    String? description,
    bool? isActive,
  }) {
    return VendorUserService(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }
}

class VendorUser {
  const VendorUser({
    required this.ordersCompleted,
    required this.completionRate,
    required this.cancellationRate,
    required this.averageRating,
    required this.totalReviews,
    required this.trustLevel,
    this.trustMessage,
    required this.vendorServices,
  });

  final int ordersCompleted;
  final num completionRate;
  final num cancellationRate;
  final num averageRating;
  final int totalReviews;
  final String trustLevel;
  final String? trustMessage;
  final List<VendorUserService> vendorServices;

  factory VendorUser.fromJson(Map<String, dynamic> json) {
    final avgRating = json['averageRating'];
    return VendorUser(
      ordersCompleted: json['ordersCompleted'],
      completionRate: json['completionRate'],
      cancellationRate: json['cancellationRate'],
      averageRating: avgRating == null ? 0 : (avgRating as num),
      totalReviews: json['totalReviews'],
      trustLevel: json['trustLevel'],
      trustMessage: json['trustMessage'],
      vendorServices: List.from(json['vendorServices'])
          .map((e) => VendorUserService.fromJson(e))
          .toList(),
    );
  }

  VendorUser copyWith({
    int? ordersCompleted,
    double? completionRate,
    double? cancellationRate,
    double? averageRating,
    int? totalReviews,
    String? trustLevel,
    String? trustMessage,
    List<VendorUserService>? vendorServices,
  }) {
    return VendorUser(
      ordersCompleted: ordersCompleted ?? this.ordersCompleted,
      completionRate: completionRate ?? this.completionRate,
      cancellationRate: cancellationRate ?? this.cancellationRate,
      averageRating: averageRating ?? this.averageRating,
      totalReviews: totalReviews ?? this.totalReviews,
      trustLevel: trustLevel ?? this.trustLevel,
      trustMessage: trustMessage ?? this.trustMessage,
      vendorServices: vendorServices ?? this.vendorServices,
    );
  }
}

enum VisibilityScore {
  $Low,
  $Medium,
  $High;

  String get label => name.replaceAll(r'$', '');

  static VisibilityScore parse(String str) =>
      values.singleWhere((e) => e.label == str);

  Color get bgColor {
    switch (this) {
      case $Low:
        return const Color(0xFFFFEBEE); // Light red - low visibility is bad
      case $Medium:
        return const Color(0xFFFFF3E0); // Light orange
      case $High:
        return const Color(0xFFE0F7FA); // Light teal - high visibility is good
    }
  }

  Color get fgColor {
    switch (this) {
      case $Low:
        return const Color(0xFFB71C1C); // Dark red - low visibility is bad
      case $Medium:
        return const Color(0xFFE65100); // Deep orange
      case $High:
        return const Color(0xFF006064); // Dark teal - high visibility is good
    }
  }
}

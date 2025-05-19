import 'customer_orders.dart';

class VendorProfile {
  VendorProfile({
    required this.id,
    required this.name,
    required this.description,
    this.existingOrder,
    this.serviceAction,
    required this.vendor,
    required this.medias,
  });

  final String id;
  final String name;
  final String description;
  final CustomerFullOrderDetails? existingOrder;
  final String? serviceAction;
  final Vendor vendor;
  final List<String> medias;

  factory VendorProfile.fromJson(Map<String, dynamic> json) {
    return VendorProfile(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      existingOrder: json['existingOrder'] != null ? CustomerFullOrderDetails.fromJson(json['existingOrder']) : null,
      serviceAction: json['serviceAction'],
      vendor: Vendor.fromJson(json['vendor']),
      medias: (json['fileUris'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}

class Vendor {
  Vendor({
    required this.id,
    required this.user,
  });

  final int id;
  final User user;

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'],
      user: User.fromJson(json['user']),
    );
  }
}

class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.createdOn,
  });

  final String id;
  final String firstName;
  final String lastName;
  final DateTime createdOn;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      createdOn: DateTime.parse(json['createdOn']),
    );
  }
}

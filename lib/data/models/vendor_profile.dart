import 'orders.dart';
import '../../utils/date_time_utils.dart';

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
  final RegularOrder? existingOrder;
  final String? serviceAction;
  final Vendor vendor;
  final List<String> medias;

  factory VendorProfile.fromJson(Map<String, dynamic> json) {
    return VendorProfile(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      existingOrder: json['existingOrder'] == null
          ? null
          : RegularOrder.fromPartialJson(json['existingOrder']),
      serviceAction: json['serviceAction'],
      vendor: Vendor.fromJson(json['vendor']),
      medias:
          (json['fileUris'] as List?)?.map((e) => e as String).toList() ?? [],
    );
  }

  VendorProfile copyWith({
    String? id,
    String? name,
    String? description,
    RegularOrder? existingOrder,
    String? serviceAction,
    Vendor? vendor,
    List<String>? medias,
    bool clearOrderDetails = false,
  }) {
    existingOrder ??= this.existingOrder;
    return VendorProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      existingOrder: clearOrderDetails ? null : existingOrder,
      serviceAction: serviceAction ?? this.serviceAction,
      vendor: vendor ?? this.vendor,
      medias: medias ?? this.medias,
    );
  }
}

class Vendor {
  Vendor({
    required this.id,
    required this.user,
    this.address,
    this.city,
    this.state,
  });

  final int id;
  final User user;
  final String? address;
  final String? city;
  final String? state;

  String? get formattedAddress {
    final parts = [address, city, state].where((e) => e != null && e.isNotEmpty);
    return parts.isEmpty ? null : parts.join(', ');
  }

  factory Vendor.fromJson(Map<String, dynamic> json) {
    return Vendor(
      id: json['id'],
      user: User.fromJson(json['user']),
      address: json['address'],
      city: json['city'],
      state: json['state'],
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
  createdOn: parseUtcSafe(json['createdOn']),
    );
  }
}

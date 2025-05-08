import '../enums.dart';
import 'user.dart';

class VendorProfile {
  VendorProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.vendor,
    required this.medias,
  });

  final String id;
  final String name;
  final String description;
  final Vendor vendor;
  final List<String> medias;

  factory VendorProfile.fromJson(Map<String, dynamic> json) {
    return VendorProfile(
      id: json['id'],
      name: json['name'],
      description: json['description'],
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
  final UserProfile user;

  factory Vendor.fromJson(Map<String, dynamic> json) {
    final roleNames = json['roleNames'] == null
        ? [Role.vendor]
        : json['roleNames'].cast<String>().map<Role>((role) => Role.values
            .singleWhere((e) => e.name.toLowerCase() == role.toLowerCase()));

    final user = json['user'];
    final userProfile = UserProfile(
      id: user['id'],
      firstName: user['firstName'],
      lastName: user['lastName'],
      email: user['email'] ?? 'dummyemail@gmail.com',
      // TODO: TBR
      phoneNumber: user['phoneNumber'] ?? '64654564',
      photoFileUri: user['photoFileUri'] ?? '',
      createdOn: DateTime.parse(user['createdOn']),
      roleNames: roleNames,
      // gender: Gender.values
      //     .singleWhere((e) => e.name == json['gender'].toLowerCase()),
    );
    return Vendor(
      id: json['id'],
      user: userProfile,
    );
  }
}

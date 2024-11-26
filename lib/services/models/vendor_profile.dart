import '../../utils/enums.dart';
import 'user.dart';

class VendorProfile {
  VendorProfile({
    required this.id,
    required this.vendor,
    required this.medias,
    required this.reviews,
  });

  final String id;
  final Vendor vendor;
  final List<String> medias;
  final List<String> reviews;

  factory VendorProfile.fromJson(Map<String, dynamic> json) {
    return VendorProfile(
      id: json['id'],
      vendor: Vendor.fromJson(json['vendor']),
      medias: json['medias'].cast<String>(),
      reviews: json['reviews'].cast<String>(),
    );
  }
}

class Vendor {
  Vendor({
    required this.id,
    required this.name,
    required this.user,
    required this.gender,
  });

  final int id;
  final String name;
  final Gender gender;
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
      phoneNumber: user['phoneNumber'],
      photoFileUri: user['photoFileUri'],
      createdOn: DateTime.parse(user['createdOn']),
      roleNames: roleNames,
    );
    return Vendor(
      id: json['id'],
      name: json['name'],
      user: userProfile,
      gender: Gender.values
          .singleWhere((e) => e.name == json['gender'].toLowerCase()),
    );
  }
}

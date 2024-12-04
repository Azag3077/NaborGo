import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../services/constants.dart';

class UserProfile {
  UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.isGuest = false,
    required this.phoneNumber,
    required this.photoFileUri,
    required this.createdOn,
    required this.roleNames,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final bool isGuest;
  final String phoneNumber;
  final String photoFileUri;
  final DateTime createdOn;
  final List<Role> roleNames;

  String get fullname => '$firstName $lastName';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final roleNames = json['roleNames'].cast<String>().map<Role>((role) => Role
        .values
        .singleWhere((e) => e.name.toLowerCase() == role.toLowerCase()));

    return UserProfile(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'] ?? 'dummy@gmail.com',
      phoneNumber: json['phoneNumber'] ?? '08012344567',
      photoFileUri: json['photoFileUri'],
      createdOn: DateTime.parse(json['createdOn']),
      roleNames: roleNames.toList(),
    );
  }

  factory UserProfile.guestUser(Role role) {
    return UserProfile(
      id: 'guestUser',
      firstName: 'Guest',
      lastName: 'User',
      isGuest: true,
      email: 'dummy@gmail.com',
      phoneNumber: '080xxxxxxx',
      photoFileUri: '',
      createdOn: DateTime.now(),
      roleNames: <Role>[role],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'createdOn': createdOn.toString(),
      'roleNames': roleNames.toString(),
    };
  }

  @override
  String toString() => jsonEncode(toJson());

  Future<void> save(FlutterSecureStorage storage) async =>
      await const FlutterSecureStorage().write(key: userKey, value: toString());

  static Future<UserProfile?> get fromStorage async {
    final user = await const FlutterSecureStorage().read(key: userKey);
    if (user != null) return UserProfile.fromJson(jsonDecode(user));
    return null;
  }
}

enum Role { customer, vendor, admin }

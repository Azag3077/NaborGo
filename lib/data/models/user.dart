import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../enums.dart';
import '../network/constants.dart';
import '../../utils/date_time_utils.dart';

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
    this.isDocumentVerified
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final bool isGuest;
  final String phoneNumber;
  final String photoFileUri;
  final DateTime createdOn;
  final List<Role> roleNames;
  final bool? isDocumentVerified;

  String get fullName => '$firstName $lastName';

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final roleNames = json['roleNames'].cast<String>().map<Role>((role) => Role
        .values
        .singleWhere((e) => e.name.toLowerCase() == role.toLowerCase()));

    return UserProfile(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      photoFileUri: json['photoFileUri'],
      isDocumentVerified: json['isDocumentVerified'],
      createdOn: parseUtcSafe(json['createdOn']),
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
      phoneNumber: '080*******',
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
      'isGuest': isGuest,
      'phoneNumber': phoneNumber,
      'photoFileUri': photoFileUri,
      'isDocumentVerified': isDocumentVerified,
      'createdOn': createdOn.toIso8601String(),
      'roleNames': roleNames.map((role) => role.name).toList(),
    };
  }

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? email,
    bool? isGuest,
    String? phoneNumber,
    String? photoFileUri,
    DateTime? createdOn,
    List<Role>? roleNames,
  }) {
    return UserProfile(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      isGuest: isGuest ?? this.isGuest,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoFileUri: photoFileUri ?? this.photoFileUri,
      createdOn: createdOn ?? this.createdOn,
      roleNames: roleNames ?? this.roleNames,
    )..save();
  }

  @override
  String toString() => jsonEncode(toJson());

  Future<void> save() async =>
      await const FlutterSecureStorage().write(key: userKey, value: toString());

  static Future<UserProfile?> get fromStorage async {
    final jsonString = await const FlutterSecureStorage().read(key: userKey);
    if (jsonString == null || jsonString.isEmpty || jsonString == '{}') {
      return null;
    }

    try {
      return UserProfile.fromJson(jsonDecode(jsonString));
    } catch (e) {
      // If parsing fails (corrupted data), return null
      return null;
    }
  }
}

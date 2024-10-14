import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants.dart';
import '../models/user.dart';

class AuthController {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthController(this._dio, this._storage);

  Future<Response<UserProfile?>> customerRegistration({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        customers,
        data: json.encode({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phoneNumber': phoneNumber,
          'password': password,
        }),
      );

      return Response<UserProfile>(
        statusMessage: response.data['Message'] ?? 'SUCCESSFUL',
        data: UserProfile.fromJson(response.data['user']),
        requestOptions: response.requestOptions,
      );
    } on DioException catch (e) {
      String? message;
      if (e.response != null) {
        final title = e.response?.data['title'];
        final msg = e.response?.data['Message'];
        message = title ?? msg;
      }

      message ??= e.message ?? 'An unknown error occurred.';

      return Response(
        statusMessage: message,
        requestOptions: e.requestOptions,
      );
    }
  }

  Future<Response<UserProfile?>> vendorRegistration({
    required String address,
    required DateTime birthDate,
    required String city,
    required String email,
    required String lastname,
    required String firstname,
    required String gender,
    required String identificationType,
    required String password,
    required String phoneNumber,
    required String state,
    required String vendorName,
    required String photoFile,
    required String identificationDocumentFile,
    required List<int> servicesId,
  }) async {
    final data = FormData.fromMap({
      'IdentificationDocumentFile': await MultipartFile.fromFile(
          identificationDocumentFile,
          filename: identificationDocumentFile.split('/').last),
      'PhotoFile': await MultipartFile.fromFile(photoFile,
          filename: photoFile.split('/').last),
      'Address': address,
      'BirthDate': birthDate,
      'City': city,
      'Email': email,
      'LastName': lastname,
      'FirstName': firstname,
      'Gender': gender,
      'IdentificationType': identificationType,
      'Password': password,
      'PhoneNumber': phoneNumber,
      'State': state,
      'VendorName': vendorName,
      // 'BankAccountNumber': '<string>',
      // 'BankCode': '<string>',
      'ServiceIds': servicesId,
    });

    try {
      final response = await _dio.post(vendors, data: data);

      return Response<UserProfile>(
        statusMessage: response.data['Message'] ?? 'SUCCESSFUL',
        data: UserProfile.fromJson(response.data['user']),
        requestOptions: response.requestOptions,
      );
    } on DioException catch (e) {
      String? message;
      if (e.response != null) {
        final title = e.response?.data['title'];
        final msg = e.response?.data['Message'];
        message = title ?? msg;
      }

      message ??= e.message ?? 'An unknown error occurred.';

      return Response(
        statusMessage: message,
        requestOptions: e.requestOptions,
      );
    }
  }

  Future<Response<UserProfile?>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        authenticate,
        data: json.encode({
          'username': username,
          'password': password,
        }),
      );

      await _storage.write(
        key: accessTokenKey,
        value: response.data['accessToken'],
      );
      await _storage.write(
        key: refreshTokenKey,
        value: response.data['refreshToken'],
      );
      await _storage.write(
        key: accessTokenExpirationDateKey,
        value: response.data['accessTokenExpirationDate'],
      );

      await _storage.write(
        key: userKey,
        value: jsonEncode(response.data['user']),
      );

      return Response<UserProfile>(
        statusMessage: response.data['Message'] ?? 'SUCCESSFUL',
        data: UserProfile.fromJson(response.data['user']),
        requestOptions: response.requestOptions,
      );
    } on DioException catch (e) {
      String? message;
      if (e.response != null) {
        final title = e.response?.data['title'];
        final msg = e.response?.data['Message'];
        message = title ?? msg;
      }

      message ??= e.message ?? 'An unknown error occurred.';

      return Response(
        statusMessage: message,
        requestOptions: e.requestOptions,
      );
    }
  }

  Future<bool> get accessTokenIsStillValid async {
    final dateString = await _storage.read(key: accessTokenExpirationDateKey);
    print(dateString);
    if (dateString == null) return false;

    final date = DateTime.parse(dateString);

    print(date);
    return true;
  }

  Future<bool> get hasTokens async =>
      await _storage.containsKey(key: accessTokenKey) &&
      await _storage.containsKey(key: refreshTokenKey);

  Future<bool> get isOnBoarded async =>
      await _storage.read(key: isOnBoardedKey) == 'true';
}

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../models/user.dart';
import '../constants.dart';

class AuthController {
  AuthController(this._dio);

  final Dio _dio;
  final _storage = const FlutterSecureStorage();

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
        filename: identificationDocumentFile.split('/').last,
      ),
      'PhotoFile': await MultipartFile.fromFile(
        photoFile,
        filename: photoFile.split('/').last,
      ),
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
      'ServiceId': servicesId,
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
  }) async =>
      await _loginWithCredentialsOrTokens(
          username: username, password: password);

  Future<Response<UserProfile?>> loginWithTokens() async =>
      await _loginWithCredentialsOrTokens();

  Future<Response<UserProfile?>> _loginWithCredentialsOrTokens({
    String? username,
    String? password,
  }) async {
    late final Response response;
    try {
      if (username != null && password != null) {
        response = await _dio.post(
          authenticate,
          data: json.encode({
            'username': username,
            'password': password,
          }),
        );
        _updateTokens(response);
        await _updateDeviceToken();
      } else {
        response = await _refreshToken();
      }

      await _storage.write(
        key: userKey,
        value: jsonEncode(response.data['user']),
      );

      await _storage.write(key: isOnBoardedKey, value: 'true');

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

  Future<Response> _refreshToken() async {
    final accessToken = await _storage.read(key: accessTokenKey);
    final refreshToken = await _storage.read(key: refreshTokenKey);

    final response = await _dio.post(
      refreshTokensEndpoint,
      data: json.encode({
        'accessToken': accessToken,
        'refreshToken': refreshToken,
      }),
    );

    await _updateTokens(response);
    return response;
  }

  Future<void> _updateTokens(Response response) async {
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
  }

  Future<void> _updateDeviceToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await _dio.post(
        deviceTokens,
        data: {
          'token': token,
        },
      );
    }
  }

  Future<bool> get tokensStillValid async {
    final dateStr = await _storage.read(key: accessTokenExpirationDateKey);
    return DateTime.tryParse(dateStr ?? '')?.isAfter(DateTime.now()) ?? false;
  }

  Future<bool> get hasTokens async =>
      await _storage.containsKey(key: accessTokenKey) &&
      await _storage.containsKey(key: refreshTokenKey);

  Future<bool> get isOnBoarded async =>
      await _storage.read(key: isOnBoardedKey) == 'true';

  Future<bool> get biometricEnabled async =>
      await _storage.read(key: biometricEnabledKey) == 'true';

  Future<void> enableBiometric() async =>
      await _storage.write(key: biometricEnabledKey, value: 'true');

  Future<String?> getAccessToken() async {
    if (!await hasTokens) return null;
    if (!await tokensStillValid) {
      await _refreshToken();
    }

    return await _storage.read(key: accessTokenKey);
  }
}

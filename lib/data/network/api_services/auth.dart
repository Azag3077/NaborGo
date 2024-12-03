import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../services/constants.dart';
import '../../../services/models/user.dart';
import '../dio_client.dart';

class AuthApiService {
  final _dioClient = DioClient();
  late final _dio = _dioClient.dio;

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

  Future<Response<UserProfile?>> loginWithCredentials({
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

  Future<Response<UserProfile?>> loginWithTokens() async {
    print({
      'accessToken': _dioClient.tokens?.access,
      'refreshToken': _dioClient.tokens?.refresh,
    });
    try {
      final response = await _dio.post(
        refreshTokensEndpoint,
        data: json.encode({
          'accessToken': _dioClient.tokens?.access,
          'refreshToken': _dioClient.tokens?.refresh,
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

  bool get hasTokens => _dioClient.tokens != null;

  Future<bool> get isOnBoarded async =>
      await _dioClient.readStorage(isOnBoardedKey) == 'true';

  Future<bool> get biometricEnabled async =>
      await _dioClient.readStorage(biometricEnabledKey) == 'true';

  Future<void> enableBiometric() async =>
      await _dioClient.updateStorageKeys({biometricEnabledKey: true});
}

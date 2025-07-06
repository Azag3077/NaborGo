import 'dart:convert';

import 'package:dio/dio.dart';

import '../../models/user.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

class AuthApiService {
  static Future<ApiResponse<UserProfile>> customerRegistration({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    required String phoneVerificationCode,
    required String emailVerificationCode,
    String? token,
    String? provider,
    String? photoFile,
  }) async {
    try {
      final data = FormData.fromMap({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'emailVerificationCode': emailVerificationCode,
        'phoneVerificationCode': phoneVerificationCode,
      });

      if (photoFile != null) {
        final file = await MultipartFile.fromFile(
          photoFile,
          filename: photoFile.split('/').last,
        );
        data.files.add(MapEntry('PhotoFile', file));
      }

      String endpoint = customersRegular;

      if (token != null && provider != null) {
        data.fields.add(MapEntry('accessToken', token));
        data.fields.add(MapEntry('signInProvider', provider));
        endpoint = customersFirebase;
      }

      final response = await DioClient.dio.post(endpoint, data: data);
      _handleUserAndTokens(response);

      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;
      if (e.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Already Registered');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> vendorRegistration({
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
    String? token,
    String? provider,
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

    String endpoint = vendorsRegular;

    if (token != null && provider != null) {
      data.fields.add(MapEntry('accessToken', token));
      data.fields.add(MapEntry('signInProvider', provider));
      endpoint = vendorsFirebase;
    }

    try {
      final response = await DioClient.dio.post(endpoint, data: data);
      _handleUserAndTokens(response);

      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;
      if (e.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Already Registered');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> loginWithCredentials({
    required String username,
    required String password,
  }) async {
    try {
      final data = {'username': username, 'password': password};
      final response =
          await DioClient.dio.post(authenticateRegular, data: data);
      _handleUserAndTokens(response);

      DioClient.updateStorageKeys({isOnBoardedKey: true});
      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;
      if (e.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Not Found');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> loginWithFirebase(
    String token,
  ) async {
    try {
      final response = await DioClient.dio.post(
        authenticateFirebase,
        data: {'accessToken': token},
      );

      _handleUserAndTokens(response);
      DioClient.updateStorageKeys({isOnBoardedKey: true});

      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;
      if (e.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Not Found');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> loginWithTokens() async {
    try {
      final response = await DioClient.dio.post(
        refreshTokensEndpoint,
        data: {
          'accessToken': DioClient.tokens?.access,
          'refreshToken': DioClient.tokens?.refresh,
        },
      );
      _handleUserAndTokens(response);

      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;
      if (error.message == 'Access token has not expired.') {
        final userString = await DioClient.readStorage(userKey);
        final user = UserProfile.fromJson(jsonDecode(userString!));

        return ApiResponse<UserProfile>(data: user);
      }

      return ApiResponse(error: error);
    }
  }

  /// Handles storing user and tokens if present in response
  static void _handleUserAndTokens(Response response) {
    if (response.data is Map) {
      final user = response.data['user'];
      if (user != null) {
        DioClient.updateUser(response.data['user']);
      }

      final accessToken = response.data['accessToken'];
      if (accessToken != null) {
        DioClient.updateTokens(response.data);
      }
    }
  }

  bool get hasTokens => DioClient.tokens != null;

  Future<bool> get isOnBoarded async =>
      await DioClient.readStorage(isOnBoardedKey) == 'true';

  Future<bool> get biometricEnabled async =>
      await DioClient.readStorage(biometricEnabledKey) == 'true';

  Future<void> enableBiometric() async =>
      await DioClient.updateStorageKeys({biometricEnabledKey: true});
}

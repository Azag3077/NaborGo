import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../pages/registration/form_fields/business_details.dart';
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
    required String phoneCode,
    required String emailCode,
    required String? token,
    required String? provider,
  }) async {
    try {
      final data = {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'emailVerificationCode': emailCode,
        'PhoneVerificationCode': phoneCode,

        /// Send this fields only if their values are available
        // if (phoneCode.isNotEmpty) 'PhoneVerificationCode': phoneCode,
      };

      String endpoint;

      if (token != null && provider != null) {
         data['accessToken'] = token;
         data['signInProvider'] = provider;
         endpoint = customersFirebase;
      }
      else{
        endpoint = customersRegular;
      }

      final response = await DioClient.dio.post(endpoint, data: data);
      _handleUserAndTokens(response);

      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;

      // Preserve backend 'validation' error type. For other error types, show generic message.
      if (error.errorType != ErrorType.validation) {
        error = error.copyWith(message: 'There was an issue creating your account. Try again later.');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> vendorRegistration({
    required String address,
    required String city,
    required String email,
    required String emailCode,
    required String lastname,
    required String firstname,
    required String password,
    required String phoneNumber,
    required String phoneCode,
    required String state,
    required String bankAccountNumber,
    required String bankCode,
    required String vendorName,
    required String? photoFile,
    required List<SelectedService> services,
    required String? token,
    required String? provider,
  }) async {
    final formData = FormData.fromMap({
      'Email': email,
      'Password': password,
      'EmailVerificationCode': emailCode,
      'VendorName': vendorName,
      'Address': address,
      'City': city,
      'State': state,
      'BankAccountNumber': bankAccountNumber,
      'BankCode': bankCode,
      'FirstName': firstname,
      'LastName': lastname,
      'PhoneNumber': phoneNumber,

      /// Send this fields only if their values are available
      if (phoneCode.isNotEmpty) 'PhoneVerificationCode': phoneCode,
      if (photoFile != null)
        'PhotoFile': await MultipartFile.fromFile(
          photoFile,
          filename: photoFile.split('/').last,
        ),
    });

    for (var serviceEntry in services.asMap().entries) {
      final key = serviceEntry.key + 1;
      final id = serviceEntry.value.id.toString();
      final description = serviceEntry.value.description;
      final images = serviceEntry.value.images;

      formData.fields.add(MapEntry('ServiceId$key', id));

      if (description != null) {
        formData.fields.add(MapEntry('ServiceDescription$key', description));
      }

      for (var image in images) {
        final value = await MultipartFile.fromFile(
          image,
          filename: image.split('/').last,
        );
        formData.files.add(MapEntry('ServiceMediaFiles$key', value));
      }
    }

    String endpoint;

    if (token != null && provider != null) {
      formData.fields.add(MapEntry('accessToken', token));
      formData.fields.add(MapEntry('signInProvider', provider));
      endpoint = vendorsFirebase;
    }
    else{
      endpoint = vendorsRegular;
    }

    try {
      final response = await DioClient.dio.post(endpoint, data: formData);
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
        DioClient.updateUserId(response.data['user']['id']);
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

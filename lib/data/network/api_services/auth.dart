import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../pages/registration/form_fields/business_details.dart';
import '../../enums.dart';
import '../../models/user.dart';
import '../../utils.dart';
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
        // Verification codes intentionally not sent in payload
      };

      String endpoint;

      if (token != null && provider != null) {
        data['accessToken'] = token;
        data['signInProvider'] = provider;
        endpoint = customersFirebase;
      } else {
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
        error = error.copyWith(
            message:
                'There was an issue creating your account. Try again later.');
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
      // Verification codes intentionally not sent in payload
      'VendorName': vendorName,
      'Address': address,
      'City': city,
      'State': state,
      'BankAccountNumber': bankAccountNumber,
      'BankCode': bankCode,
      'FirstName': firstname,
      'LastName': lastname,
      'PhoneNumber': phoneNumber,
    });

    // Add profile photo with compression if provided
    if (photoFile != null) {
      final file = await multipartFile(photoFile);
      formData.files.add(MapEntry('PhotoFile', file));
    }

    for (var serviceEntry in services.asMap().entries) {
      final key = serviceEntry.key + 1;
      final id = serviceEntry.value.id.toString();
      final description = serviceEntry.value.description;
      final images = serviceEntry.value.images;
      final pricingType = serviceEntry.value.pricingType;
      final startingPrice = serviceEntry.value.startingPrice;
      final priceItemNames = serviceEntry.value.priceItemNames;
      final priceItemAmounts = serviceEntry.value.priceItemAmounts;
      final priceItemIsNegotiables = serviceEntry.value.priceItemIsNegotiables;

      formData.fields.add(MapEntry('ServiceId$key', id));

      if (description != null) {
        formData.fields.add(MapEntry('ServiceDescription$key', description));
      }

      // Add pricing information
      if (pricingType != null) {
        formData.fields.add(
            MapEntry('ServicePricingType$key', pricingType.value.toString()));

        if (pricingType == VendorServicePricingType.startingFrom) {
          // Only send startingPrice if it has a value greater than 0
          if (startingPrice != null && startingPrice > 0) {
            formData.fields.add(
                MapEntry('ServiceStartingPrice$key', startingPrice.toString()));
          }
        } else if (pricingType == VendorServicePricingType.fixed) {
          // Add price item names, amounts, and negotiable flags (skip items with null or 0 amounts)
          for (var i = 0; i < priceItemNames.length; i++) {
            final name = priceItemNames[i];
            final amount =
                priceItemAmounts.length > i ? priceItemAmounts[i] : null;
            final isNegotiable = priceItemIsNegotiables.length > i
                ? priceItemIsNegotiables[i]
                : false;

            // Only add if amount is not null and greater than 0
            if (amount != null && amount > 0) {
              formData.fields.add(MapEntry('ServicePriceItemNames$key', name));
              formData.fields.add(
                  MapEntry('ServicePriceItemAmounts$key', amount.toString()));
              formData.fields.add(MapEntry('ServicePriceItemIsNegotiables$key',
                  isNegotiable.toString()));
            }
          }
        }
      }

      // Add service images with compression
      for (var image in images) {
        final file = await multipartFile(image);
        formData.files.add(MapEntry('ServiceMediaFiles$key', file));
      }
    }

    String endpoint;

    if (token != null && provider != null) {
      formData.fields.add(MapEntry('accessToken', token));
      formData.fields.add(MapEntry('signInProvider', provider));
      endpoint = vendorsFirebase;
    } else {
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

  static Future<ApiResponse<UserProfile>> becomeVendor({
    required String address,
    required String city,
    required String state,
    required String bankAccountNumber,
    required String bankCode,
    required String vendorName,
    required List<SelectedService> services,
  }) async {
    final formData = FormData.fromMap({
      'VendorName': vendorName,
      'Address': address,
      'City': city,
      'State': state,
      'BankAccountNumber': bankAccountNumber,
      'BankCode': bankCode,
    });

    for (var serviceEntry in services.asMap().entries) {
      final key = serviceEntry.key + 1;
      final id = serviceEntry.value.id.toString();
      final description = serviceEntry.value.description;
      final images = serviceEntry.value.images;
      final pricingType = serviceEntry.value.pricingType;
      final startingPrice = serviceEntry.value.startingPrice;
      final priceItemNames = serviceEntry.value.priceItemNames;
      final priceItemAmounts = serviceEntry.value.priceItemAmounts;
      final priceItemIsNegotiables = serviceEntry.value.priceItemIsNegotiables;

      formData.fields.add(MapEntry('ServiceId$key', id));

      if (description != null) {
        formData.fields.add(MapEntry('ServiceDescription$key', description));
      }

      if (pricingType != null) {
        formData.fields.add(
            MapEntry('ServicePricingType$key', pricingType.value.toString()));

        if (pricingType == VendorServicePricingType.startingFrom) {
          if (startingPrice != null && startingPrice > 0) {
            formData.fields.add(
                MapEntry('ServiceStartingPrice$key', startingPrice.toString()));
          }
        } else if (pricingType == VendorServicePricingType.fixed) {
          for (var i = 0; i < priceItemNames.length; i++) {
            final name = priceItemNames[i];
            final amount =
                priceItemAmounts.length > i ? priceItemAmounts[i] : null;
            final isNegotiable = priceItemIsNegotiables.length > i
                ? priceItemIsNegotiables[i]
                : false;

            if (amount != null && amount > 0) {
              formData.fields.add(MapEntry('ServicePriceItemNames$key', name));
              formData.fields.add(
                  MapEntry('ServicePriceItemAmounts$key', amount.toString()));
              formData.fields.add(MapEntry('ServicePriceItemIsNegotiables$key',
                  isNegotiable.toString()));
            }
          }
        }
      }

      for (var image in images) {
        final file = await multipartFile(image);
        formData.files.add(MapEntry('ServiceMediaFiles$key', file));
      }
    }

    try {
      final response = await DioClient.dio.post(vendorsBecomeVendor, data: formData);
      _handleUserAndTokens(response);

      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (e) {
      ApiError error = e.error as ApiError;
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

  /// Check if a user exists with the given Uid and SignInProvider
  /// Returns true if user exists, false otherwise
  static Future<ApiResponse<bool>> checkUserExists({
    required String uid,
    required String signInProvider,
  }) async {
    try {
      final response = await DioClient.dio.get(
        '/users/exists',
        queryParameters: {
          'Uid': uid,
          'SignInProvider': signInProvider,
        },
      );

      // Backend returns {exists: true/false}
      final exists = response.data['exists'] as bool? ?? false;
      return ApiResponse<bool>(data: exists);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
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

        // If user data doesn't exist in storage, return error
        if (userString == null || userString.isEmpty || userString == '{}') {
          return ApiResponse(
              error: error.copyWith(
            message: 'Session expired. Please login again.',
          ));
        }

        final user = UserProfile.fromJson(jsonDecode(userString));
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

  Future<bool> get hasSavedCredentials async {
    final username = await DioClient.readStorage('biometric_username');
    final password = await DioClient.readStorage('biometric_password');
    return username != null && password != null;
  }

  Future<void> enableBiometric(String username, String password) async {
    await DioClient.updateStorageKeys({
      biometricEnabledKey: true,
      'biometric_username': username,
      'biometric_password': password,
    });
  }

  Future<void> disableBiometric() async {
    const storage = FlutterSecureStorage();
    await Future.wait([
      storage.delete(key: biometricEnabledKey),
      storage.delete(key: 'biometric_username'),
      storage.delete(key: 'biometric_password'),
    ]);
  }

  Future<Map<String, String>?> getSavedCredentials() async {
    final username = await DioClient.readStorage('biometric_username');
    final password = await DioClient.readStorage('biometric_password');

    if (username == null || password == null) return null;

    return {'username': username, 'password': password};
  }
}

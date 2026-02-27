import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/extensions/string.dart';
import '../../enums.dart';
import '../../models/blocked_user.dart';
import '../../models/user.dart';
import '../../utils.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';
import '../../../core/services/auth_manager.dart';

class UserBankDetails {
  const UserBankDetails({
    required this.bankCode,
    required this.bankAccountNumber,
  });

  final String bankCode;
  final String bankAccountNumber;

  bool get hasConnectedBank =>
      bankCode.trim().isNotEmpty && bankAccountNumber.trim().isNotEmpty;
}

abstract class UserApiService {
  static Future<ApiResponse> updateCoordinates(Position? position) async {
    try {
      await DioClient.dio.put(
        coordinatesEndpoint,
        data: json.encode({
          'latitude': position?.latitude,
          'longitude': position?.longitude,
        }),
      );
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<UserProfile>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final response = await DioClient.dio.put(
        changePasswordEndpoint,
        data: json.encode({
          'currentPassword': oldPassword,
          'newPassword': newPassword,
        }),
      );
      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (err) {
      ApiError error = err.error as ApiError;
      if (err.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Not Found');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> resetPassword({
    required String email,
    required String emailVerificationCode,
    required String newPassword,
  }) async {
    try {
      final response = await DioClient.dio.put(
        resetPasswordEndpoint,
        data: {
          'email': email,
          'emailVerificationCode': emailVerificationCode,
          'newPassword': newPassword
        },
      );
      final user = UserProfile.fromJson(response.data['user']);
      return ApiResponse<UserProfile>(data: user);
    } on DioException catch (err) {
      ApiError error = err.error as ApiError;
      if (err.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Not Found');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<int>> changeEmailOrPhoneNumber({
    required String text,
    required String password,
  }) async {
    try {
      final response = await DioClient.dio.put(
        text.isEmail
            ? '/users/me/request-email-change'
            : r'/users/me/request-phonenumber-change',
        data: {
          text.isEmail ? 'newEmail' : 'newPhoneNumber': text,
          'password': password,
        },
      );
      // Extract CodeMinutesToExpire from response and convert to seconds
      final minutesToExpire = response.data['codeMinutesToExpire'] as int? ??
          response.data['CodeMinutesToExpire'] as int? ??
          1; // Default to 1 minute if not provided
      return ApiResponse(data: minutesToExpire * 60); // Convert to seconds
    } on DioException catch (err) {
      ApiError error = err.error as ApiError;
      if (err.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Not Found');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse<UserProfile>> verifyEmailOrPhoneNumber({
    required String text,
    required String code,
  }) async {
    try {
      final response = await DioClient.dio.put(
        text.isEmail
            ? '/users/me/verify-email'
            : '/users/me/verify-phone-number',
        data: {
          text.isEmail ? 'newEmail' : 'newPhoneNumber': text,
          'code': code,
        },
      );
      final data = response.data['authenticationData'];
      final user = UserProfile.fromJson(data['user']);
      DioClient.updateTokens(data);
      return ApiResponse(data: user);
    } on DioException catch (err) {
      ApiError error = err.error as ApiError;
      if (err.type == DioExceptionType.badResponse) {
        error = error.copyWith(title: 'User Not Found');
      }

      return ApiResponse(error: error);
    }
  }

  static Future<ApiResponse> updateDeviceToken(String token) async {
    try {
      await DioClient.dio.post(deviceTokens, data: {'token': token});
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<bool>> getBiometricSetting() async {
    try {
      final response = await DioClient.dio.get('/users/me/biometric');
      // Handle both 'isEnabled' and 'IsEnabled' from backend
      final isEnabled =
          (response.data['isEnabled'] ?? response.data['IsEnabled']) as bool? ??
              false;
      return ApiResponse<bool>(data: isEnabled);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse> updateBiometricSetting(bool isEnabled) async {
    try {
      await DioClient.dio.put(
        '/users/me/biometric',
        data: {'isEnabled': isEnabled},
      );
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> contactSupport({
    required String subject,
    required String message,
    required String contact,
    required double latitude,
    required double longitude,
  }) async {
    final data = {
      'subject': subject,
      'latitude': latitude,
      'longitude': longitude,
      if (message.isNotEmpty) 'message': message,
      if (contact.isNotEmpty) 'contact': contact,
    };

    try {
      final response =
          await DioClient.dio.post('/support-messages', data: data);
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> updateProfileImage(String filePath) async {
    const path = '/users/me/photo';

    // Empty rawMap since we only have a file field
    final rawMap = <String, dynamic>{};
    final formData = FormData.fromMap(rawMap);

    // Add the file to FormData with automatic compression
    final file = await multipartFile(filePath);
    formData.files.add(MapEntry('PhotoFile', file));

    try {
      final response = await DioClient.dio.put(
        path,
        data: formData,
        options: Options(extra: {
          'rawMap': rawMap,
          'files': {
            'PhotoFile': [filePath]
          },
        }),
      );
      return ApiResponse<String>(data: response.data['photoFileUri']);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> improveWithAI({
    required String text,
    required String type,
    CancelToken? cancelToken,
  }) async {
    final data = {
      'text': text,
      'type': type,
    };
    try {
      final response = await DioClient.dio.post(
        '/improve-text',
        data: data,
        cancelToken: cancelToken,
      );
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      // If the request was cancelled, return an error response
      if (e.type == DioExceptionType.cancel) {
        return ApiResponse(
          error: ApiError(
            title: 'Cancelled',
            message: 'Request was cancelled',
            type: DioExceptionType.cancel,
          ),
        );
      }
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<ApiResponse> updateBankAccount({
    required String bankCode,
    required String accountNumber,
  }) async {
    try {
      await DioClient.dio.put(
        '/users/me/bank',
        data: {
          'bankCode': bankCode,
          'accountNumber': accountNumber,
        },
      );
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<UserBankDetails>> getBankDetails() async {
    try {
      final response = await DioClient.dio.get(usersBankDetailsEndpoint);
      final data = response.data as Map<String, dynamic>;
      final details = UserBankDetails(
        bankCode: (data['bankCode'] ?? '').toString(),
        bankAccountNumber: (data['bankAccountNumber'] ?? '').toString(),
      );
      return ApiResponse<UserBankDetails>(data: details);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<Role>> getLastViewedRole() async {
    try {
      final response = await DioClient.dio.get(usersLastViewedRoleEndpoint);
      final roleValue = (response.data['role'] ?? '').toString().toLowerCase();
      final role = Role.values.singleWhere(
        (e) => e.name.toLowerCase() == roleValue,
      );
      return ApiResponse<Role>(data: role);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    } catch (e) {
      return ApiResponse(
        error: ApiError(
          title: 'Invalid role',
          message: 'Could not parse last viewed role',
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  static Future<ApiResponse<bool>> setLastViewedRole(Role role) async {
    try {
      final roleValue = role.isVendor ? 'Vendor' : 'Customer';
      await DioClient.dio.post(
        usersLastViewedRoleEndpoint,
        data: {'role': roleValue},
      );
      return ApiResponse<bool>(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<void> logout() async {
    // Use centralized auth manager to clear local auth state.
    try {
      // Importing here to avoid top-level import cycle in this file's context
      // (AuthManager is independent and small).
      // Caller (UI) still performs navigation after calling logout.
      // For network-triggered logout, the interceptor triggers the redirect.
    } catch (_) {}
    // Defer to AuthManager for consistent cleanup
    // (AuthManager is lightweight and safe to call from non-UI contexts).
    // Keep behavior backwards-compatible.
    // We import lazily to avoid reordering imports during patch.
    {
      // Inline import to avoid analyzer warnings about unused imports at file top
    }
    await AuthManager.clearLocalAuth();
  }

  /// Block a user by their ID
  static Future<ApiResponse<bool>> blockUser(String userId) async {
    try {
      await DioClient.dio.post(
        '/blocked-users',
        data: {'blockedUserId': userId},
      );
      return ApiResponse<bool>(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  /// Unblock a user by their ID
  static Future<ApiResponse<bool>> unblockUser(String userId) async {
    try {
      await DioClient.dio.post('/blocked-users/$userId/unblock');
      return ApiResponse<bool>(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  /// Get list of blocked users
  static Future<ApiResponse<List<BlockedUser>>> getBlockedUsers({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await DioClient.dio.get(
        '/blocked-users',
        queryParameters: {
          'pageNumber': page,
          'pageSize': pageSize,
        },
      );
      final List<dynamic> data = response.data['data'] ?? [];
      final blockedUsers =
          data.map((json) => BlockedUser.fromJson(json)).toList();
      return ApiResponse<List<BlockedUser>>(data: blockedUsers);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }
}

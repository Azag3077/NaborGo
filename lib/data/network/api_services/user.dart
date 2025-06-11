import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

import '../../models/user.dart';
import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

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

  static Future<ApiResponse> updateDeviceToken(String token) async {
    try {
      await DioClient.dio.post(deviceTokens, data: {'token': token});
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
    }
  }

  static Future<ApiResponse<String>> contactSupport({
    required String subject,
    required String message,
    List<String> filePaths = const [],
  }) async {
    final data = FormData.fromMap({'Subject': subject});

    if (message.isNotEmpty) {
      data.fields.add(MapEntry('Message', message));
    }

    for (String path in filePaths) {
      final filename = path.split('/').last;
      final file = await MultipartFile.fromFile(path, filename: filename);
      data.files.add(MapEntry('Files', file));
    }

    try {
      final response = await DioClient.dio.post('/contact-support', data: data);
      return ApiResponse<String>(data: response.data);
    } on DioException catch (e) {
      return ApiResponse(error: e.error as ApiError);
    }
  }

  static Future<void> logout() async {
    await DioClient().clearToken();
    await DioClient.updateUser({});
  }
}

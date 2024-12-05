import 'dart:convert';

import 'package:dio/dio.dart';

import '../api_response.dart';
import '../constants.dart';
import '../dio_client.dart';

abstract class UserApiService {
  static Future<ApiResponse> updateCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      await DioClient.dio.put(
        coordinatesEndpoint,
        data: json.encode({
          'latitude': latitude,
          'longitude': longitude,
        }),
      );
      return ApiResponse(data: true);
    } on DioException catch (err) {
      return ApiResponse(error: err.error as ApiError);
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
}

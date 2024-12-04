import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../services/constants.dart';
import '../dio_client.dart';

abstract class UserApiService {
  static final _dio = DioClient().dio;

  static Future<void> updateCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      await _dio.put(
        coordinatesEndpoint,
        data: json.encode({
          'latitude': latitude,
          'longitude': longitude,
        }),
      );
    } on DioException catch (e) {
      String? message;
      if (e.response != null) {
        final title = e.response?.data['title'];
        final msg = e.response?.data['Message'];
        message = title ?? msg;
      }

      message ??= e.message ?? 'An unknown error occurred.';
    }
  }
}

import 'dart:convert';

import 'package:dio/dio.dart';

import '../constants.dart';
import '../service.dart';

class UserController {
  UserController(this._dio);

  final Dio _dio;
  final _auth = ApiServices.auth;

  Future<void> updateCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final accessToken = await _auth.getAccessToken();
    try {
      await _dio.put(
        coordinatesEndpoint,
        data: json.encode({
          'latitude': latitude,
          'longitude': longitude,
        }),
        options: Options(headers: {
          'Authorization': 'Bearer $accessToken',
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

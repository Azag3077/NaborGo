import 'package:dio/dio.dart';

import '../constants.dart';

class DeviceTokenController {
  DeviceTokenController(this._dio);

  final Dio _dio;

  Future update(String token) async {
    await _dio.post(
      deviceTokens,
      data: {
        'token': token,
      },
    );
  }
}
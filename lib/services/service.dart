import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'constants.dart';
import 'controller/auth.dart';
import 'controller/services.dart';
import 'controller/user.dart';

class CustomInterceptors extends Interceptor {
  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        break;
      case DioExceptionType.sendTimeout:
        break;
      case DioExceptionType.receiveTimeout:
        break;
      case DioExceptionType.badCertificate:
        break;
      case DioExceptionType.badResponse:
        break;
      case DioExceptionType.cancel:
        break;
      case DioExceptionType.connectionError:
        var msg = 'Connection error. Please check your internet and try again.';
        return handler.next(err.copyWith(message: msg));
      case DioExceptionType.unknown:
        break;
    }
    super.onError(err, handler);
  }
}

class ApiServices {
  static final _dio = Dio()
    ..options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      queryParameters: {'api-version': apiVersion},
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'text/plain',
        'Authorization': apiKey,
      },
    )
    ..interceptors.add(CustomInterceptors())
    ..interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      enabled: kDebugMode,
      logPrint: (msg) => log(msg.toString(), name: 'debugLog'),
    ));

  final auth = AuthController(_dio);
  late final user = UserController(_dio, auth);
  final services = ServicesController(_dio);
}

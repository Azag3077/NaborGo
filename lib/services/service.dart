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
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        const msg = "We couldn't complete the request because "
            'the request timed-out. Please try again.';
        err = err.copyWith(message: msg);
        break;

      case DioExceptionType.connectionError:
        const msg = 'Connection error. Please '
            'check your internet and try again.';
        err = err.copyWith(message: msg);
        break;

      case DioExceptionType.badCertificate:
        break;
      case DioExceptionType.badResponse:
        break;
      case DioExceptionType.cancel:
        break;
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
      },
    )
    ..interceptors.add(CustomInterceptors())
    ..interceptors.add(PrettyDioLogger(
      request: false,
      requestHeader: true,
      enabled: kDebugMode,
      logPrint: (msg) => log(msg.toString(), name: 'debugLog'),
    ));

  final auth = AuthController(_dio);
  late final user = UserController(_dio, auth);
  late final services = ServicesController(_dio, auth);
}

import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../core/extensions/duration.dart';
import '../core/extensions/string.dart';
import '../utils/debug_log.dart';
import 'constants.dart';
import 'controller/auth.dart';
import 'controller/services.dart';
import 'controller/user.dart';

class CustomInterceptors extends Interceptor {
  late DateTime _startTime;

  String get _duration => DateTime.now().difference(_startTime).toStr();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final url = '${options.baseUrl}${options.path}';
    log('[${options.method}] $url');
    _startTime = DateTime.now();
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log('[RESPONSE-${response.statusCode}] ${response.statusMessage} => DURATION: $_duration');
    debugLog(response.data);
    super.onResponse(response, handler);
  }

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    log('[${err.type.name.title}] => DURATION: $_duration');
    debugLog(err.response?.data);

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
      enabled: kDebugMode,
      logPrint: (msg) => log(msg.toString(), name: 'debugLog'),
    ));

  static final auth = AuthController(_dio);
  static final user = UserController(_dio);
  static final services = ServicesController(_dio);
}

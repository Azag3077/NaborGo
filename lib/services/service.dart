import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

final options = BaseOptions(
  baseUrl: baseUrl,
  connectTimeout: const Duration(seconds: 8),
  receiveTimeout: const Duration(seconds: 8),
  queryParameters: {'api-version': apiVersion},
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'text/plain',
    'Authorization': apiKey,
  },
);

class ApiServices {
  static final _dio = Dio(options)
    ..interceptors.add(CustomInterceptors())
    ..interceptors.add(PrettyDioLogger());
  static const _storage = FlutterSecureStorage();

  static final auth = AuthController(_dio, _storage);
  static final user = UserController(_dio, _storage);
  static final services = ServicesController(_dio);
}

void printYellow(String message) {
  // const String yellow = '\x1B[33m';
  // const String reset = '\x1B[0m';
  // print('$yellow$message$reset');
}

void azag() {
  final a = {
    'type': 'https://tools.ietf.org/html/rfc9110#section-15.5.1',
    'title': 'One or more validation errors occurred.',
    'status': 400,
    'errors': {
      'Email': [
        'The Email field is required.',
        'The email address is invalid.'
      ],
      'LastName': ['The LastName field is required.'],
      'Password': ['The Password field is required.'],
      'FirstName': ['The FirstName field is required.'],
      'PhoneNumber': [
        'The PhoneNumber field is required.',
        'The phone number is invalid.'
      ]
    },
    'traceId': '00-65f1b56b78ccd7e477d2b3da13f63cf7-bdc6bd8e4bcd5800-00'
  };
  final msg = const JsonEncoder.withIndent(' ').convert(a);

  printYellow(msg);
}

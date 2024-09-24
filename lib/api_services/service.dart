import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/extensions/duration.dart';
import 'constants.dart';
import 'controller/auth.dart';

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
    super.onResponse(response, handler);
  }

  @override
  Future onError(DioException e, ErrorInterceptorHandler handler) async {
    log('[ERROR-${e.response?.statusCode}] => DURATION: $_duration');
    log(e.response?.data.toString() ?? '');
    log(e.toString() ?? '');
    log(e.type.toString() ?? '');
    log(e.response?.data.toString() ?? '');
    if (e.response?.data != null) {
      // log(const JsonEncoder.withIndent('  ').convert(e.response!.data));
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      // TODO: Handle this case.
      case DioExceptionType.sendTimeout:
      // TODO: Handle this case.
      case DioExceptionType.receiveTimeout:
      // TODO: Handle this case.
      case DioExceptionType.badCertificate:
      // TODO: Handle this case.
      case DioExceptionType.badResponse:
      // TODO: Handle this case.
      case DioExceptionType.cancel:
      // TODO: Handle this case.
      case DioExceptionType.connectionError:
      // TODO: Handle this case.
      case DioExceptionType.unknown:
      // TODO: Handle this case.
    }
    super.onError(e, handler);
  }
}

final options = BaseOptions(
  baseUrl: baseUrl,
  connectTimeout: const Duration(seconds: 5),
  receiveTimeout: const Duration(seconds: 3),
  queryParameters: {'api-version': apiVersion},
  headers: {
    'Content-Type': 'application/json',
    'Accept': 'text/plain',
    'Authorization': apiKey,
  },
);

class ApiServices {
  static final _dio = Dio(options)..interceptors.add(CustomInterceptors());
  static const _storage = FlutterSecureStorage();

  static final auth = AuthController(_dio, _storage);
// static final user = UserController(_dio, _storage);
// static final admin = AdminController(_dio, _storage);
}

// void main() {
//   // ANSI escape codes
//   const String reset = '\x1B[0m';
//   const String green = '\x1B[32m';
//   const String blue = '\x1B[34m';
//   const String red = '\x1B[31m';
//
//   // Example Dart object
//   Map<String, dynamic> data = {
//     'name': 'John',
//     'age': 30,
//     'city': 'New York',
//     'isStudent': false,
//   };
//
//   // Convert to JSON string
//   String jsonString = jsonEncode(data);
//
//   // Print colored JSON
//   print('$green{\n'); // Start of JSON
//   jsonString.split(',').forEach((element) {
//     print('  $red${element.trim()},');
//   });
//   print('$green}'); // End of JSON
// }

void printYellow(String message) {
  const String yellow = '\x1B[33m';
  const String reset = '\x1B[0m';
  print('$yellow$message$reset');
}

void main() {
  final a = {
    "type": "https://tools.ietf.org/html/rfc9110#section-15.5.1",
    "title": "One or more validation errors occurred.",
    "status": 400,
    "errors": {
      "Email": [
        "The Email field is required.",
        "The email address is invalid."
      ],
      "LastName": ["The LastName field is required."],
      "Password": ["The Password field is required."],
      "FirstName": ["The FirstName field is required."],
      "PhoneNumber": [
        "The PhoneNumber field is required.",
        "The phone number is invalid."
      ]
    },
    "traceId": "00-65f1b56b78ccd7e477d2b3da13f63cf7-bdc6bd8e4bcd5800-00"
  };
  final msg = const JsonEncoder.withIndent(' ').convert(a);

  printYellow(msg);
}

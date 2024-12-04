// import 'dart:developer';
//
// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:pretty_dio_logger/pretty_dio_logger.dart';
//
// import 'constants.dart';
// import 'controller/auth.dart';
// import 'controller/device_token_controller.dart';
// import 'controller/services.dart';
// import 'controller/user.dart';
//
// class CustomInterceptors extends Interceptor {
//   @override
//   Future onError(DioException err, ErrorInterceptorHandler handler) async {
//     switch (err.type) {
//       case DioExceptionType.connectionTimeout:
//       case DioExceptionType.sendTimeout:
//       case DioExceptionType.receiveTimeout:
//         const msg = "We couldn't complete the request because "
//             'the request timed-out. Please try again.';
//         err = err.copyWith(message: msg);
//         break;
//
//       case DioExceptionType.connectionError:
//         const msg = 'Connection error. Please '
//             'check your internet and try again.';
//         err = err.copyWith(message: msg);
//         break;
//
//       case DioExceptionType.badCertificate:
//         break;
//       case DioExceptionType.badResponse:
//         break;
//       case DioExceptionType.cancel:
//         break;
//       case DioExceptionType.unknown:
//         break;
//     }
//     super.onError(err, handler);
//   }
// }
//
// class ApiServices {
//   final FlutterSecureStorage _storage = const FlutterSecureStorage();
//
//   // Static Dio instance (shared configuration)
//   static final Dio _dio = Dio()
//     ..options = BaseOptions(
//       baseUrl: baseUrl,
//       connectTimeout: const Duration(seconds: 8),
//       receiveTimeout: const Duration(seconds: 8),
//       queryParameters: {'api-version': apiVersion},
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'text/plain',
//       },
//     )
//     ..interceptors.add(CustomInterceptors())
//     ..interceptors.add(PrettyDioLogger(
//       request: false,
//       requestHeader: true,
//       enabled: kDebugMode,
//       logPrint: (msg) => log(msg.toString(), name: 'debugLog'),
//     ));
//   late final AuthController auth;
//   late final UserController user;
//   late final ServicesController services;
//   late final DeviceTokenController deviceTokens;
//
// // <<<<<<< HEAD
// //   final auth = AuthController(_dio);
// //   late final user = UserController(_dio, auth);
// //   late final services = ServicesController(_dio, auth);
// // =======
//   // Initialize API services
//   ApiServices();
//
//   Future<void> initialize() async {
//     auth = AuthController(_dio);
//
//     final accessToken = await _storage.read(key: accessTokenKey);
//
//     if (accessToken != null) {
//       _dio.options.headers['Authorization'] = 'Bearer $accessToken';
//     }
//     user = UserController(_dio, auth);
//     services = ServicesController(_dio, auth);
//     deviceTokens = DeviceTokenController(_dio);
//   }
// // >>>>>>> a8165641f51321b1cf15c62100419fcf6fdafe1e
// }

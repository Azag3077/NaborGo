import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../services/constants.dart';
import 'interceptors/error_interceptor.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  final Dio _dio = Dio();

  Dio get dio => _dio;

  Tokens? tokens;
  bool _isInitialized = false;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  DioClient._internal() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      queryParameters: {'api-version': apiVersion},
    );

    _dio.interceptors
      ..add(PrettyDioLogger(
          request: false,
          requestHeader: true,
          enabled: kDebugMode,
          logPrint: (msg) => log(msg.toString(), name: 'DioLog')))
      ..add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (tokens != null) {
            options.headers['Authorization'] = 'Bearer ${tokens!.access}';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) async {
          if (response.data is Map &&
              response.data['accessToken']?.isNotEmpty) {
            _updateTokens(response.data);
          }

          return handler.next(response);
        },
      ))
      ..add(CustomInterceptors());
  }

  Future<void> initializeClient() async {
    if (_isInitialized) return;
    if (!await _hasTokens) return;

    final accessToken = await _secureStorage.read(key: accessTokenKey);
    final refreshToken = await _secureStorage.read(key: refreshTokenKey);
    final expirationDate =
        await _secureStorage.read(key: accessTokenExpirationDateKey);

    tokens = Tokens(
      access: accessToken!,
      refresh: refreshToken!,
      expirationDate: expirationDate!,
    );
    _isInitialized = true;
  }

  Future<bool> get _hasTokens async =>
      await _secureStorage.containsKey(key: accessTokenKey) &&
      await _secureStorage.containsKey(key: refreshTokenKey);

  Future<void> _updateTokens(Map<String, dynamic> data) async {
    tokens = Tokens(
      access: data['accessToken'],
      refresh: data['refreshToken'],
      expirationDate: data['accessTokenExpirationDate'],
    );

    await updateStorageKeys({
      accessTokenKey: tokens!.access,
      refreshTokenKey: tokens!.refresh,
      accessTokenExpirationDateKey: tokens!.expirationDate,
    });
  }

  Future<void> clearToken() async {
    tokens = null;
    await _secureStorage.delete(key: accessTokenKey);
    await _secureStorage.delete(key: refreshTokenKey);
    await _secureStorage.delete(key: accessTokenExpirationDateKey);
  }

  Future<void> updateStorageKeys(Map<String, dynamic> data) async =>
      data.entries.map((entry) async => await _secureStorage.write(
          key: entry.key, value: entry.value.toString()));

  Future<String?> readStorage(String key) async =>
      await _secureStorage.read(key: key);
}

class Tokens {
  Tokens({
    required this.access,
    required this.refresh,
    required this.expirationDate,
  });

  final String access;
  final String refresh;
  final String expirationDate;

  DateTime get datetime => DateTime.parse(expirationDate);

  bool get hasExpired => datetime.isAfter(DateTime.now());
}

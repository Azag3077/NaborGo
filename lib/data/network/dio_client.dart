import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'constants.dart';
import 'interceptor.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  static final Dio _dio = Dio();

  static Dio get dio => _dio;

  static Tokens? tokens;
  bool _isInitialized = false;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  DioClient._internal() {
    _init();
  }

  Future<void> _init() async {
    final dir = await getTemporaryDirectory();
    final hiveDir = Directory('${dir.path}/dio_cache');
    final cacheStore = HiveCacheStore(hiveDir.path);

    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      queryParameters: {'api-version': apiVersion},
    );

    _dio.interceptors
      ..add(
        PrettyDioLogger(
          requestBody: true,
          enabled: !kDebugMode,
          logPrint: (msg) => log(msg.toString(), name: 'DioLog'),
        ),
      )
      // ..add(
      //   DioCacheInterceptor(
      //     options: CacheOptions(
      //       store: cacheStore,
      //       policy: CachePolicy.forceCache,
      //       hitCacheOnErrorCodes: [401, 403],
      //       hitCacheOnNetworkFailure: true,
      //       priority: CachePriority.normal,
      //       maxStale: const Duration(days: 7),
      //     ),
      //   ),
      // )
      ..add(
        CustomInterceptor(),
      );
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

  static Future<void> updateTokens(Map<String, dynamic> data) async {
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

  static Future<void> updateUser(Map<String, dynamic> data) async =>
      await updateStorageKeys({userKey: jsonEncode(data)});

  Future<void> clearToken() async {
    tokens = null;
    // Azagpword!1
    // Azagpword!1
    await _secureStorage.delete(key: accessTokenKey);
    await _secureStorage.delete(key: refreshTokenKey);
    await _secureStorage.delete(key: accessTokenExpirationDateKey);
  }

  static Future<void> updateStorageKeys(Map<String, dynamic> data) async {
    for (var entry in data.entries) {
      await _secureStorage.write(
        key: entry.key,
        value: entry.value.toString(),
      );
    }
  }

  static Future<String?> readStorage(String key) async =>
      await _secureStorage.read(key: key);

  static Future<void> refreshToken() async {
    await dio.post(
      refreshTokensEndpoint,
      data: {
        'accessToken': tokens?.access,
        'refreshToken': tokens?.refresh,
      },
    );
  }

  static Future<Response> retry(RequestOptions requestOptions) async {
    var data = requestOptions.data;

    if (data is FormData) {
      data = data.clone();
    }

    final retryResponse = await dio.request(
      requestOptions.path,
      data: data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: requestOptions.headers,
        extra: requestOptions.extra,
      ),
    );

    return retryResponse;
  }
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

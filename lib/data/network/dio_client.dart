import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'constants.dart';
import 'interceptor.dart';
import '../../utils/date_time_utils.dart';

class DioClient {
  static final DioClient _instance = DioClient._internal();

  factory DioClient() => _instance;

  static final Dio _dio = Dio();

  static Dio get dio => _dio;

  static Tokens? tokens;
  static CancelToken? cancelToken;
  bool _isInitialized = false;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  // Callback for token refresh - used to reconnect SignalR
  static void Function()? onTokenRefreshed;

  DioClient._internal() {
    _init();
  }

  Future<void> _init() async {
    // If you need HTTP caching later, re-enable HiveCacheStore init here.

    // Determine effective base URL. In debug/profile, fall back to devBaseUrl
    // so local runs don't require a define every time. In release, fail-fast.
    String effectiveBaseUrl = baseUrl;
    if (effectiveBaseUrl.isEmpty) {
      if (kReleaseMode) {
        throw StateError(
          'BASE_URL is not defined. Provide it via --dart-define=BASE_URL=... '
          'in your run/build command or IDE launch config.',
        );
      } else {
        debugPrint(
            '[DioClient] BASE_URL not provided. Using devBaseUrl for non-release build.');
        effectiveBaseUrl = devBaseUrl;
      }
    }

    _dio.options = BaseOptions(
        baseUrl: effectiveBaseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 20),
        // Increased send timeout for large file uploads (10MB max)
        sendTimeout: const Duration(seconds: 60));

    _dio.interceptors
      ..add(
        PrettyDioLogger(
          requestBody: true,
          enabled: kDebugMode,
          // logPrint: (msg) => log(msg.toString(), name: 'DioLog'),
        ),
      )
      // ..add(
      //   DioCacheInterceptor(
      //     options: CacheOptions(
      //       store: cacheStore,
      //       policy: CachePolicy.request,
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

    // Validate tokens before using them
    if (accessToken == null || accessToken.isEmpty ||
        refreshToken == null || refreshToken.isEmpty ||
        expirationDate == null || expirationDate.isEmpty) {
      debugPrint('[DioClient] Invalid tokens in storage, clearing');
      await _secureStorage.delete(key: accessTokenKey);
      await _secureStorage.delete(key: refreshTokenKey);
      await _secureStorage.delete(key: accessTokenExpirationDateKey);
      return;
    }

    tokens = Tokens(
      access: accessToken,
      refresh: refreshToken,
      expirationDate: expirationDate,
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

    // Reset auth failure flags after successful token update
    CustomInterceptor.resetAuthFlags();
  }

  static Future<void> updateUserId(String userId) async =>
      await updateStorageKeys({userIdKey: userId});

  static Future<void> updateUser(Map<String, dynamic> data) async =>
      await updateStorageKeys({userKey: jsonEncode(data)});

  Future<void> clearToken() async {
    tokens = null;
    await _secureStorage.delete(key: accessTokenKey);
    await _secureStorage.delete(key: refreshTokenKey);
    await _secureStorage.delete(key: accessTokenExpirationDateKey);
  }

  static Future<void> updateStorageKeys(Map<String, dynamic> data) async {
    for (var entry in data.entries) {
      await _secureStorage.write(key: entry.key, value: entry.value.toString());
    }
  }

  static Future<String?> readStorage(String key) async =>
      await _secureStorage.read(key: key);

  static Future<void> refreshToken({bool forceRefresh = false, int retryCount = 0}) async {
    const maxRetries = 2;
    
    try {
      // Don't attempt refresh if tokens are null or empty
      if (tokens == null || tokens!.access.isEmpty || tokens!.refresh.isEmpty) {
        debugPrint('[DioClient] No valid tokens to refresh, skipping');
        throw DioException(
          requestOptions: RequestOptions(path: refreshTokensEndpoint),
          message: 'No tokens available for refresh',
        );
      }

      // Check if token has actually expired before attempting refresh
      // Skip this check if forceRefresh is true (e.g., when backend returns 401)
      if (!forceRefresh && tokens != null && !tokens!.hasExpired) {
        debugPrint('[DioClient] Token has not expired yet. Skipping refresh.');
        return;
      }

      debugPrint(
          '[DioClient] Attempting token refresh${forceRefresh ? ' (forced)' : ''}${retryCount > 0 ? ' (retry $retryCount/$maxRetries)' : ''}');

      final response = await dio.post(
        refreshTokensEndpoint,
        data: {
          'accessToken': tokens!.access,
          'refreshToken': tokens!.refresh,
        },
      );

      if (response.data is Map && response.data['accessToken'] != null) {
        await updateTokens(response.data as Map<String, dynamic>);
        debugPrint('[DioClient] Token refresh successful');

        // Notify listeners (e.g., SignalR) that token has been refreshed
        onTokenRefreshed?.call();
      } else {
        debugPrint('[DioClient] ⚠️ Refresh response missing accessToken');
        throw DioException(
          requestOptions: RequestOptions(path: refreshTokensEndpoint),
          message: 'Invalid refresh response',
        );
      }
    } on DioException catch (e) {
      // If server says token hasn't expired, that's actually OK - we can continue using it
      if (e.response?.statusCode == 400 &&
          e.response?.data is Map &&
          e.response?.data['Message']?.toString().contains('has not expired') ==
              true) {
        debugPrint(
            '[DioClient] Token has not expired according to server, continuing with existing token');
        return; // Don't rethrow - this is not actually an error
      }

      // Retry on network failures (but not on 401/403 which indicate invalid tokens)
      final shouldRetry = retryCount < maxRetries && 
          (e.type == DioExceptionType.connectionTimeout ||
           e.type == DioExceptionType.receiveTimeout ||
           e.type == DioExceptionType.connectionError ||
           e.type == DioExceptionType.unknown);
      
      if (shouldRetry) {
        debugPrint('[DioClient] Network error during refresh, retrying...');
        await Future.delayed(Duration(seconds: retryCount + 1));
        return refreshToken(forceRefresh: forceRefresh, retryCount: retryCount + 1);
      }

      debugPrint('[DioClient] Token refresh failed: ${e.type} - ${e.message}');
      // Let callers handle refresh failures (they may want to clear auth & redirect).
      rethrow;
    } catch (e) {
      debugPrint('[DioClient] Unexpected error during token refresh: $e');
      rethrow;
    }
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

  DateTime get datetime => parseUtcSafe(expirationDate);

  bool get hasExpired => datetime.isBefore(DateTime.now().toUtc());
}

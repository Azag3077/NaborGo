import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'api_response.dart';
import 'dio_client.dart';
import 'constants.dart';
import '../../core/services/auth_redirect.dart';
import '../../core/services/auth_manager.dart';
import '../../main.dart';

class CustomInterceptor extends Interceptor {
  /// Retry request that Timed-out [_retry] more time.
  final _retry = 2;
  static bool _isRefreshing = false;
  static bool _hasFailedRefresh = false;

  /// Reset auth flags - call this after successful login
  static void resetAuthFlags() {
    _isRefreshing = false;
    _hasFailedRefresh = false;
    debugPrint('[Interceptor] Auth flags reset');
  }

  /// Close any open loading dialogs to prevent stuck UI
  void _closeLoadingDialogs() {
    try {
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        // Check if there's a dialog showing
        if (Navigator.of(context).canPop()) {
          Navigator.of(context, rootNavigator: true).pop();
          debugPrint('[Interceptor] Closed loading dialog');
        }
      }
    } catch (e) {
      debugPrint('[Interceptor] Error closing dialog: $e');
    }
  }

  /// Logout user and clear all auth data
  Future<void> _performLogout() async {
    if (_hasFailedRefresh) {
      debugPrint('[Interceptor] Already logged out, skipping');
      return;
    }

    _hasFailedRefresh = true;
    _closeLoadingDialogs();

    try {
      await AuthManager.clearLocalAuth();
    } catch (e) {
      debugPrint('[Interceptor] Error clearing auth: $e');
    }

    debugPrint('[Interceptor] Redirecting to login');
    AuthRedirect.trigger();
  }

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    // Proactively refresh if token is expired (prevents 401)
    if (DioClient.tokens != null &&
        DioClient.tokens!.access.isNotEmpty &&
        DioClient.tokens!.refresh.isNotEmpty &&
        DioClient.tokens!.hasExpired &&
        !_isRefreshing) {
      debugPrint('[Interceptor] Token expired, refreshing proactively');
      _isRefreshing = true;

      try {
        await DioClient.refreshToken(forceRefresh: true);
        _isRefreshing = false;
        debugPrint('[Interceptor] Proactive refresh completed successfully');
      } catch (e) {
        _isRefreshing = false;
        debugPrint('[Interceptor] Proactive refresh failed: $e');
        // Don't block request - let it fail and handle in onError
      }
    }

    if (DioClient.tokens != null) {
      options.headers['Authorization'] = 'Bearer ${DioClient.tokens!.access}';
    }

    if (options.method.toUpperCase() == 'POST' ||
        options.method.toUpperCase() == 'PUT') {
      options.extra['idempotencyKey'] ??= const Uuid().v4();
      options.headers['Idempotency-Key'] = options.extra['idempotencyKey'];
    }

    options.extra['requestAttempt'] = options.extra['requestAttempt'] ?? 0;

    options.cancelToken = DioClient.cancelToken = CancelToken();

    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    super.onResponse(response, handler);
    DioClient.cancelToken = null;
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    DioClient.cancelToken = null;
    final requestOptions = err.requestOptions;
    final int attempt = requestOptions.extra['requestAttempt'] ?? 0;
    final bool isRetryable = _shouldRetry(err) && attempt < _retry;

    // Handle 401 Unauthorized - token refresh or logout
    final status = err.response?.statusCode;
    if (status == 401) {
      final isRefreshRequest = requestOptions.path == refreshTokensEndpoint;

      // If already failed refresh, just logout immediately
      if (_hasFailedRefresh) {
        debugPrint(
            '[Interceptor] Already failed refresh, passing error through');
        final error = _buildApiError(err);
        return handler.next(err.copyWith(error: error));
      }

      // Don't try to refresh if this IS the refresh endpoint failing
      if (isRefreshRequest) {
        debugPrint('[Interceptor] Refresh endpoint failed, logging out');
        await _performLogout();
        final error = _buildApiError(err);
        return handler.next(err.copyWith(error: error));
      }

      // Prevent concurrent refresh attempts
      if (_isRefreshing) {
        debugPrint('[Interceptor] Refresh already in progress, waiting...');

        // Wait for refresh to complete (max 10 seconds - increased from 5)
        int waitCount = 0;
        while (_isRefreshing && waitCount < 100) {
          await Future.delayed(const Duration(milliseconds: 100));
          waitCount++;
        }

        if (waitCount >= 100) {
          debugPrint('[Interceptor] ⚠️ Timeout waiting for concurrent refresh');
        }

        // Check if refresh succeeded and token is valid
        if (DioClient.tokens != null &&
            !DioClient.tokens!.hasExpired &&
            !_hasFailedRefresh) {
          debugPrint(
              '[Interceptor] Refresh completed successfully after ${waitCount * 100}ms, retrying request');
          requestOptions.headers['Authorization'] =
              'Bearer ${DioClient.tokens!.access}';

          try {
            // Rebuild FormData if needed
            dynamic retryData = requestOptions.data;
            if (requestOptions.data is FormData &&
                requestOptions.extra.containsKey('rawMap') &&
                requestOptions.extra.containsKey('files')) {
              final rawMap =
                  Map<String, dynamic>.from(requestOptions.extra['rawMap']);
              final filesMap =
                  Map<String, dynamic>.from(requestOptions.extra['files']);
              final rebuiltFormData = FormData.fromMap(rawMap);

              for (final entry in filesMap.entries) {
                final key = entry.key;
                final paths = List<String>.from(entry.value);
                for (final path in paths) {
                  final file = await MultipartFile.fromFile(
                    path,
                    filename: path.split('/').last,
                  );
                  rebuiltFormData.files.add(MapEntry(key, file));
                }
              }
              retryData = rebuiltFormData;
            }

            final retryResponse = await DioClient.dio.request(
              requestOptions.path,
              data: retryData,
              queryParameters: requestOptions.queryParameters,
              options: Options(
                method: requestOptions.method,
                headers: requestOptions.headers,
              ),
            );
            return handler.resolve(retryResponse);
          } catch (e) {
            debugPrint('[Interceptor] Retry after refresh failed: $e');
          }
        } else {
          debugPrint(
              '[Interceptor] Refresh failed or token still expired, not retrying');
        }

        final error = _buildApiError(err);
        return handler.next(err.copyWith(error: error));
      }

      // If no tokens exist, this is likely a guest user or fresh install
      // Don't logout - just pass the error through
      if (DioClient.tokens == null ||
          DioClient.tokens!.access.isEmpty ||
          DioClient.tokens!.refresh.isEmpty) {
        debugPrint(
            '[Interceptor] No tokens to refresh (likely guest user), passing error through');
        final error = _buildApiError(err);
        return handler.next(err.copyWith(error: error));
      }

      _isRefreshing = true;
      debugPrint(
          '[Interceptor] 401 on ${requestOptions.path}, attempting refresh');

      try {
        // Force refresh even if local token hasn't expired (backend rejected it)
        await DioClient.refreshToken(forceRefresh: true);

        // Refresh succeeded
        if (DioClient.tokens != null) {
          debugPrint(
              '[Interceptor] Refresh succeeded, retrying original request');
          requestOptions.headers['Authorization'] =
              'Bearer ${DioClient.tokens!.access}';

          // Rebuild FormData if needed
          dynamic retryData = requestOptions.data;
          if (requestOptions.data is FormData &&
              requestOptions.extra.containsKey('rawMap') &&
              requestOptions.extra.containsKey('files')) {
            final rawMap =
                Map<String, dynamic>.from(requestOptions.extra['rawMap']);
            final filesMap =
                Map<String, dynamic>.from(requestOptions.extra['files']);
            final rebuiltFormData = FormData.fromMap(rawMap);

            for (final entry in filesMap.entries) {
              final key = entry.key;
              final paths = List<String>.from(entry.value);
              for (final path in paths) {
                final file = await MultipartFile.fromFile(
                  path,
                  filename: path.split('/').last,
                );
                rebuiltFormData.files.add(MapEntry(key, file));
              }
            }
            retryData = rebuiltFormData;
          }

          final retryResponse = await DioClient.dio.request(
            requestOptions.path,
            data: retryData,
            queryParameters: requestOptions.queryParameters,
            options: Options(
              method: requestOptions.method,
              headers: requestOptions.headers,
            ),
          );

          _isRefreshing = false;
          return handler.resolve(retryResponse);
        }
      } catch (e) {
        debugPrint('[Interceptor] Refresh failed: $e');
        _isRefreshing = false;
        await _performLogout();
      }

      _isRefreshing = false;
    }

    if (isRetryable) {
      try {
        dynamic retryData = requestOptions.data;

        // ✅ Rebuild FormData using rawMap and file paths from requestOptions.extra
        if (requestOptions.data is FormData &&
            requestOptions.extra.containsKey('rawMap') &&
            requestOptions.extra.containsKey('files')) {
          final rawMap =
              Map<String, dynamic>.from(requestOptions.extra['rawMap']);
          final filesMap =
              Map<String, dynamic>.from(requestOptions.extra['files']);

          final rebuiltFormData = FormData.fromMap(rawMap);

          for (final entry in filesMap.entries) {
            final key = entry.key;
            final paths = List<String>.from(entry.value);

            for (final path in paths) {
              final file = await MultipartFile.fromFile(
                path,
                filename: path.split('/').last,
              );
              rebuiltFormData.files.add(MapEntry(key, file));
            }
          }

          retryData = rebuiltFormData;
        }

        final retryResponse = await DioClient.dio.request(
          requestOptions.path,
          data: retryData,
          queryParameters: requestOptions.queryParameters,
          cancelToken: requestOptions.cancelToken,
          options: Options(
            method: requestOptions.method,
            headers: requestOptions.headers,
            responseType: requestOptions.responseType,
            contentType: requestOptions.contentType,
            extra: {
              ...requestOptions.extra,
              'requestAttempt': attempt + 1,
            },
            followRedirects: requestOptions.followRedirects,
            validateStatus: requestOptions.validateStatus,
            receiveDataWhenStatusError:
                requestOptions.receiveDataWhenStatusError,
            sendTimeout: requestOptions.sendTimeout,
            receiveTimeout: requestOptions.receiveTimeout,
          ),
        );

        return handler.resolve(retryResponse);
      } on DioException catch (e) {
        ApiResponse(error: e.error as ApiError);
        err = e;
        // Close any loading dialogs after all retries exhausted
        debugPrint('[Interceptor] All retries exhausted, closing dialogs');
        _closeLoadingDialogs();
      }
    }

    final error = _buildApiError(err);
    return handler.next(err.copyWith(error: error));
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.unknown ||
        err.type == DioExceptionType.connectionError;
  }

  ApiError _buildApiError(DioException err) {
    String message;
    String title = '';
    Map<String, dynamic>? errors;
    String? type;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'The request timed-out because it took so long. '
            'Please check your network connection and try again.';
        break;

      case DioExceptionType.badCertificate:
        message = 'An unexpected error occurred, please try again.';

      case DioExceptionType.badResponse:
        if (err.response?.data is Map) {
          final data = Map<String, dynamic>.from(err.response!.data as Map);
          title = data['title']?.toString() ?? 'Unknown error';
          final backendMessage = _extractBackendMessage(data);
          errors = _extractErrors(data);
          type = data['ErrorType']?.toString();
          final validationMessage = _extractValidationMessage(errors);

          // Only show backend message if ErrorType is "Client"
          // For other error types (ApplicationError, ServerError, etc.), show generic message
          if (type != null && type.toLowerCase() == 'needsfurtheraction') {
            message = backendMessage ??
                validationMessage ??
                (title.isNotEmpty ? title : 'Something went wrong. Please try again.');
          } else if (type != null && type.toLowerCase() == 'notfound') {
            message = 'Something went wrong. Please try again.';
          } else {
            message = backendMessage ??
                validationMessage ??
                (title.isNotEmpty
                    ? title
                    : 'Something went wrong. Please try again later.');
          }
        } else {
          final msg = err.response?.data;
          title = 'Unknown error';
          message = 'An unknown error occurred';
          
          if (msg is String && !msg.startsWith(r'<!DOCTYPE html>')) {
            message = msg;
          }
        }

      case DioExceptionType.cancel:
        title = 'Request Canceled';
        message = 'The request was interrupted.';

      case DioExceptionType.connectionError:
        message = 'Connection error. Please check '
            'your internet connection and try again.';

      case DioExceptionType.unknown:
        title = 'Unknown Error';
        message = 'An Unknown Error occurred, please try again. '
            'If issue persists, please report.';
    }

    final error = ApiError(
      title: title,
      message: message,
      type: err.type,
      errors: errors,
      errorType: type,
    );

    return error;
  }

  String? _extractBackendMessage(Map<String, dynamic> data) {
    final candidates = [
      data['Message'],
      data['message'],
      data['detail'],
      data['Detail'],
    ];

    for (final candidate in candidates) {
      if (candidate is String) {
        final text = candidate.trim();
        if (text.isNotEmpty) return text;
      }
    }

    return null;
  }

  Map<String, dynamic>? _extractErrors(Map<String, dynamic> data) {
    final rawErrors = data['errors'];
    if (rawErrors is Map) {
      return Map<String, dynamic>.from(rawErrors);
    }

    return null;
  }

  String? _extractValidationMessage(Map<String, dynamic>? errors) {
    if (errors == null || errors.isEmpty) return null;

    for (final value in errors.values) {
      if (value is String) {
        final msg = value.trim();
        if (msg.isNotEmpty) return msg;
      }

      if (value is List) {
        for (final item in value) {
          if (item is String) {
            final msg = item.trim();
            if (msg.isNotEmpty) return msg;
          }
        }
      }
    }

    return null;
  }
}

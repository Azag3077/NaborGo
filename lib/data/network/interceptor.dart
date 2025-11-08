import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import 'api_response.dart';
import 'dio_client.dart';
import 'api_services/auth.dart';
import 'constants.dart';
import 'package:flutter/foundation.dart';
import '../../core/services/auth_redirect.dart';
import '../../core/services/auth_manager.dart';

class CustomInterceptor extends Interceptor {
  /// Retry request that Timed-out [_retry] more time.
  final _retry = 2;
  static bool _hasRedirected = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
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

    // If the server says the user is unauthenticated, attempt a token
    // refresh first (unless this request was the refresh endpoint). If
    // refresh fails, perform centralized cleanup and redirect to login.
    final status = err.response?.statusCode;
    if (status == 401 && !_hasRedirected) {
      // Avoid attempting to refresh when the failing request *is* the
      // refresh endpoint itself to prevent loops.
      final isRefreshRequest = requestOptions.path == refreshTokensEndpoint;

      if (!isRefreshRequest) {
        debugPrint('[Interceptor] Received 401 for ${requestOptions.path}. Attempting token refresh...');
        // First try the lightweight client-level refresh which updates tokens
        // directly from the refresh endpoint. This reduces dependency on
        // higher-level API behavior and keeps the flow simple.
        try {
          await DioClient.refreshToken();

          if (DioClient.tokens != null) {
            debugPrint('[Interceptor] Refresh succeeded; retrying original request with new token.');
            requestOptions.headers['Authorization'] = 'Bearer ${DioClient.tokens!.access}';

            final retryResponse = await DioClient.dio.request(
              requestOptions.path,
              data: requestOptions.data,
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
          }
        } catch (e) {
          debugPrint('[Interceptor] DioClient.refreshToken failed: $e');
          // Fall back to higher-level API flow which also returns user data
          // and handles specific backend error messages.
          try {
            final refreshResp = await AuthApiService.loginWithTokens();
            if (refreshResp.error == null && DioClient.tokens != null) {
              debugPrint('[Interceptor] AuthApiService.loginWithTokens succeeded; retrying request.');
              requestOptions.headers['Authorization'] = 'Bearer ${DioClient.tokens!.access}';

              final retryResponse = await DioClient.dio.request(
                requestOptions.path,
                data: requestOptions.data,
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
            }
          } catch (e2) {
            debugPrint('[Interceptor] AuthApiService.loginWithTokens also failed: $e2');
          }
        }
      }

      _hasRedirected = true;
      try {
        // Centralized cleanup
        await AuthManager.clearLocalAuth();
      } catch (_) {}

      debugPrint('[Interceptor] Redirecting to login after failed refresh.');
      // Trigger UI navigation (no-op if not set).
      AuthRedirect.trigger();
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
          title = err.response?.data['title'] ?? 'Unknown error';
          message =
              err.response?.data['Message'] ?? 'An unknown error occurred';
          errors = err.response?.data['errors'];
          type = err.response?.data['ErrorType'];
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
}

import 'package:dio/dio.dart';

import '../../core/extensions/string.dart';
import 'api_response.dart';
import 'dio_client.dart';

class CustomInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (DioClient.tokens != null) {
      options.headers['Authorization'] = 'Bearer ${DioClient.tokens!.access}';
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data is Map) {
      final String? accessToken = response.data['accessToken'];
      if (accessToken?.isNotEmpty ?? false) {
        DioClient.updateTokens(response.data);
      }
    }
    super.onResponse(response, handler);
  }

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    String title = err.type.name.camelCaseToWords;
    String message = '';
    Map<String, dynamic>? errors;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'The request timed-out because it took so long. '
            'Please check your network connection and try again.';

      case DioExceptionType.badCertificate:
        message = 'An unexpected error occurred, please try again.';

      case DioExceptionType.badResponse:
        title = err.response?.data['title'] ?? 'Unknown error';
        message = err.response?.data['Message'] ?? 'An unknown error occurred';
        errors = err.response?.data['errors'];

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
    );
    return handler.next(err.copyWith(error: error));
  }
}

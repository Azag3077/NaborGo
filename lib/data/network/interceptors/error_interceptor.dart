import 'package:dio/dio.dart';

class CustomInterceptors extends Interceptor {
  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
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
        final response = Response(
          requestOptions: err.requestOptions,
        );
        err = err.copyWith(response: response);
        return handler.next(err.copyWith(message: msg));
      case DioExceptionType.unknown:
        break;
    }
    super.onError(err, handler);
  }
}

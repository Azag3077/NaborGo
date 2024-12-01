class ApiResponse<T> {
  ApiResponse({
    required this.message,
    required this.status,
    this.data,
    this.error,
  });

  final String message;
  final ResponseStatus status;
  final T? data;
  final T? error;

  ApiResponse failed() {
    return ApiResponse(
      message: message,
      status: ResponseStatus.pending,
    );
  }

  ApiResponse<T> copyWith({
    String? message,
    int? statusCode,
    ResponseStatus? status,
    T? data,
  }) {
    return ApiResponse<T>(
      message: message ?? this.message,
      status: status ?? this.status,
      data: data ?? this.data,
    );
  }
}

enum ResponseStatus {
  pending,
  success,
  failed,
  network,
  unknown,
}

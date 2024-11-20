class ApiError {
  final String type;
  final String title;
  final String status;
  final String detail;
  final String instance;

  ApiError({
    required this.type,
    required this.title,
    required this.status,
    required this.detail,
    required this.instance,
  });

  factory ApiError.fromJson(Map<String, String> json) {
    return ApiError(
      type: json['type']!,
      title: json['title']!,
      status: json['status']!,
      detail: json['detail']!,
      instance: json['instance']!,
    );
  }

  Map<String, String> toJson() {
    return {
      type: type,
      title: title,
      status: status,
      detail: detail,
      instance: instance,
    };
  }
}

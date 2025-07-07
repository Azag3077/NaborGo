import 'file_string.dart';

class MessageDto {
  MessageDto({
    required this.orderId,
    this.isRegularOrder,
    this.message,
    this.files = const [],
    this.latitude,
    this.longitude,
  });

  final String orderId;
  bool? isRegularOrder;
  final String? message;
  final List<FileString> files;
  final double? latitude;
  final double? longitude;

  factory MessageDto.fromJson(Map<String, dynamic> json) {
    return MessageDto(
      orderId: json['orderId'],
      isRegularOrder: json['isRegularOrder'],
      message: json['message'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      files: (json['files'] as List<dynamic>?)
              ?.map((e) => FileString.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'isRegularOrder': isRegularOrder,
      'message': message,
      'latitude': latitude,
      'longitude': longitude,
      'files': files.map((f) => f.toJson()).toList(),
    };
  }
}

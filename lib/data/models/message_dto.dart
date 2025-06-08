import 'file_string.dart';

class MessageDto {
  MessageDto({
    required this.orderId,
    required this.senderUserId,
    this.message,
    this.files = const [],
    this.sentTime,
    this.latitude,
    this.longitude,
  });

  final String orderId;
  final String senderUserId;
  final String? message;
  final List<FileString> files;
  final DateTime? sentTime;
  final double? latitude;
  final double? longitude;

  factory MessageDto.fromJson(Map<String, dynamic> json) {
    return MessageDto(
      orderId: json['orderId'],
      senderUserId: json['senderUserId'],
      message: json['message'],
      sentTime: json['sentTime'] != null
          ? DateTime.tryParse(json['sentTime'])
          : null,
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
      'senderUserId': senderUserId,
      'message': message,
      'sentTime': sentTime?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'files': files.map((f) => f.toJson()).toList(),
    };
  }
}

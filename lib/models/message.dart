import 'package:image_picker/image_picker.dart';

class MessageData {
  MessageData({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.text = '',
    this.attachments = const [],
    this.medias = const [],
    this.audio,
    this.isRead = false,
    required this.sentTime,
  });

  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final List<XFile> attachments;
  final List<String> medias;
  final String? audio;
  final bool isRead;
  final DateTime sentTime;
}

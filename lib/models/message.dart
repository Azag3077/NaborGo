class MessageData {
  MessageData({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.text = '',
    this.attachment,
    this.media,
    this.audio,
    this.isRead = false,
    required this.sentTime,
  });

  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final String? attachment;
  final String? media;
  final String? audio;
  final bool isRead;
  final DateTime sentTime;
}

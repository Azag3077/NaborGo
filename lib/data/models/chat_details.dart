class ChatDetails {
  const ChatDetails({
    this.imageUrl,
    required this.id,
    required this.username,
    required this.message,
    required this.datetime,
    this.isRead = false,
  });

  final String id;
  final String? imageUrl;
  final String username;
  final String message;
  final DateTime datetime;
  final bool isRead;

  ChatDetails markAsRead() => ChatDetails(
        id: id,
        imageUrl: imageUrl,
        username: username,
        message: message,
        datetime: datetime,
        isRead: true,
      );
}

class CallDetails {
  const CallDetails({
    this.imageUrl,
    required this.id,
    required this.username,
    required this.duration,
    required this.datetime,
    required this.status,
  });

  final String id;
  final String? imageUrl;
  final String username;
  final Duration duration;
  final DateTime datetime;
  final CallStatus status;
}

enum CallStatus {
  ongoing,
  missed,
  unanswered,
  rejected,
}

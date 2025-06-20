class Notification {
  const Notification({
    required this.title,
    required this.message,
    required this.isRead,
    this.screenIdentifier,
    this.entityId,
    required this.id,
  });

  final String id;
  final String title;
  final String message;
  final bool isRead;
  final String? screenIdentifier;
  final String? entityId;

  Notification markAsRead() => Notification(
    id: id,
    title: title,
    message: message,
    isRead: true,
    screenIdentifier: screenIdentifier,
    entityId: entityId,
  );

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      isRead: json['isRead'] as bool,
      screenIdentifier: json['screenIdentifier'] as String?,
      entityId: json['entityId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'isRead': isRead,
      'screenIdentifier': screenIdentifier,
      'entityId': entityId,
    };
  }
}
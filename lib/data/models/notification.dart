class Notification {
  const Notification({
    required this.title,
    required this.isRead,
    required this.id,
    this.message,
    this.screenIdentifier,
    this.entityId,
    this.isViewable = true,
  });

  final String id;
  final String title;
  final String? message;
  final bool isRead;
  final String? screenIdentifier;
  final String? entityId;
  final bool isViewable;

  Notification markAsRead() => Notification(
        id: id,
        title: title,
        message: message,
        isRead: true,
        screenIdentifier: screenIdentifier,
        entityId: entityId,
        isViewable: isViewable,
      );

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'],
      isRead: json['isRead'] as bool,
      screenIdentifier: json['screenIdentifier'] as String?,
      entityId: json['entityId'] as String?,
      isViewable: json['isViewable'] as bool? ?? true,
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
      'isViewable': isViewable,
    };
  }
}

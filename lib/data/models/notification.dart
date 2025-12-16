class Notification {
  const Notification({
    required this.title,
    required this.isRead,
    required this.id,
    required this.createdOn,
    this.message,
    this.screenIdentifier,
    this.entityId,
    this.isViewable = true,
  });

  final String id;
  final String title;
  final String? message;
  final bool isRead;
  final DateTime createdOn;
  final String? screenIdentifier;
  final String? entityId;
  final bool isViewable;

  Notification markAsRead() => Notification(
        id: id,
        title: title,
        message: message,
        isRead: true,
        createdOn: createdOn,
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
      createdOn: DateTime.parse(json['createdOn'] as String),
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
      'createdOn': createdOn.toIso8601String(),
      'screenIdentifier': screenIdentifier,
      'entityId': entityId,
      'isViewable': isViewable,
    };
  }

  /// Format createdOn as relative time (e.g., "now", "5m ago", "today", "yesterday")
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(createdOn);

    if (difference.inSeconds < 30) {
      return 'now';
    } else if (difference.inMinutes < 1) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24 && now.day == createdOn.day) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 0 && now.day == createdOn.day) {
      return 'today';
    } else if (difference.inDays == 1 ||
        (now.day - createdOn.day == 1 && difference.inHours < 48)) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months}mo ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years}y ago';
    }
  }
}

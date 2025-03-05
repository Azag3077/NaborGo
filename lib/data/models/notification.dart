class Notification {
  const Notification({
    required this.title,
    required this.subtitle,
    this.isRead = false,
  });

  final String title;
  final String subtitle;
  final bool isRead;

  Notification markAsRead() => Notification(
        title: title,
        subtitle: subtitle,
        isRead: true,
      );
}

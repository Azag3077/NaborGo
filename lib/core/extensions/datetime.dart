import 'package:intl/intl.dart';

extension DatetimeUtils on DateTime {
  String toStr([String format = 'dd MMM, yyyy']) =>
      DateFormat(format).format(this);

  String get toMonDayAndTime => DateFormat('MMM dd, hh:mm aaa').format(this);

  String get toMonDayYearAndTime =>
      DateFormat('MMM dd yyyy, hh:mm aaa').format(this);

  // 'Mon - 6 Jan, 2025',
  String get fmtOnlyMonthDayYear =>
      DateFormat('EEE - dd MMM, yyyy').format(this);

  // 11:50pm
  String get fmtOnlyTime => DateFormat('hh:mm aaa').format(this).toLowerCase();

  String get toDateAndTime {
    final formattedDate = DateFormat(r"EEEE, d'th' MMMM - h:mma").format(this);
    return formattedDate.replaceFirst('th', getDaySuffix(day));
  }

  String toTimeAgoWithShortSuffix() {
    final now = DateTime.now().toUtc();
    final difference = now.difference(this);

    const suffix = ' ago';

    if (difference.inSeconds < 60) {
      return 'now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '${mins}m$suffix';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '${hours}h$suffix';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '${days}d$suffix';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w$suffix';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();

      return '$months mon${months == 1 ? '' : 's'}$suffix';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years yr${years == 1 ? '' : 's'}$suffix';
    }
  }

  String timeAgo1() {
    final now = DateTime.now().toUtc();
    final difference = now.difference(this);

    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '$mins min${mins == 1 ? '' : 's'} ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '$hours hr${hours == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '$days day${days == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks wk${weeks == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months mon${months == 1 ? '' : 's'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '$years yr${years == 1 ? '' : 's'} ago';
    }
  }

  String fullTimeAgo() {
    final difference = DateTime.now().toUtc().difference(this);

    int totalSeconds = difference.inSeconds;
    final years = totalSeconds ~/ (365 * 24 * 3600);
    totalSeconds %= 365 * 24 * 3600;

    final months = totalSeconds ~/ (30 * 24 * 3600);
    totalSeconds %= 30 * 24 * 3600;

    final weeks = totalSeconds ~/ (7 * 24 * 3600);
    totalSeconds %= 7 * 24 * 3600;

    final days = totalSeconds ~/ (24 * 3600);
    totalSeconds %= 24 * 3600;

    final hours = totalSeconds ~/ 3600;
    totalSeconds %= 3600;

    final minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;

    final parts = <String>[];

    if (years > 0) parts.add('$years yr${years > 1 ? 's' : ''}');
    if (months > 0) parts.add('$months mon${months > 1 ? 's' : ''}');
    if (weeks > 0) parts.add('$weeks wk${weeks > 1 ? 's' : ''}');
    if (days > 0) parts.add('$days day${days > 1 ? 's' : ''}');
    if (hours > 0) parts.add('$hours hr${hours > 1 ? 's' : ''}');
    if (minutes > 0) parts.add('$minutes min${minutes > 1 ? 's' : ''}');
    if (seconds > 0 || parts.isEmpty) {
      parts.add('$seconds sec${seconds > 1 ? 's' : ''}');
    }

    return parts.join(', ');
  }
}

String getDaySuffix(int day) {
  if (day >= 11 && day <= 13) {
    return 'th';
  }
  switch (day % 10) {
    case 1:
      return 'st';
    case 2:
      return 'nd';
    case 3:
      return 'rd';
    default:
      return 'th';
  }
}

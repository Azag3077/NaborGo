import 'package:intl/intl.dart';

extension DatetimeUtils on DateTime {
  String toStr([String format = 'dd MMM, yyyy']) =>
      DateFormat(format).format(this);

  String get toMonDayAndTime => DateFormat('MMM dd, hh:mm aaa').format(this);
  String get toMonDayYearAndTime =>
      DateFormat('MMM dd yyyy, hh:mm aaa').format(this);

  String get toDateAndTime {
    final formattedDate = DateFormat(r"EEEE, d'th' MMMM - h:mma").format(this);
    return formattedDate.replaceFirst('th', getDaySuffix(day));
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

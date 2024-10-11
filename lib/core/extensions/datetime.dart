import 'package:intl/intl.dart';

extension DatetimeUtils on DateTime {
  String toStr([String format = 'dd MMM, yyyy']) =>
      DateFormat(format).format(this);
}

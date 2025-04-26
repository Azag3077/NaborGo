import 'string.dart';

extension DoubleUtils on num {
  String delimit([int dp = 0]) {
    final parts = toStringAsFixed(dp).split('.');

    final result = parts.first.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );

    if (dp == 0) {
      return result;
    }

    return '$result.${parts[1]}';
  }

  String toPrice({String currency = '₦', int dp = 0}) =>
      '$currency${delimit(dp)}';

  String toDistanceString() {
    if (this < 1000) {
      return '${toStringAsFixed(2)} meters away';
    } else if (this < 1000000) {
      double kilometers = this / 1000;
      return '${kilometers.toStringAsFixed(4)} km away';
    } else if (this < 10000000) {
      double millions = this / 1000000;
      return '${millions.toStringAsFixed(2)} M km away';
    } else {
      double billions = this / 1000000000;
      return '${billions.toStringAsFixed(4)} B km away';
    }
  }
}

extension DistanceFormatter on num {
  String formatDistance({bool includeAway = true}) {
    String suffix = includeAway ? ' away' : '';

    if (this < 1.0) {
      final meters = (this * 1000).round();
      return '${_format(meters)} m$suffix';
    } else if (this < 1000) {
      return '${_format(this)} km$suffix';
    } else if (this < 1000000) {
      final k = (this / 1000);
      return '${_format(k)}k km$suffix';
    } else {
      final m = (this / 1000000);
      return '${_format(m)}M km$suffix';
    }
  }

  String _format(num value) {
    final n = value.toStringAsFixed(1);
    final parts = n.split('.');

    if (int.parse(parts.last) > 0) return n;

    return parts.first;
  }
}

extension ByteSizeFormatter on num {
  String toReadableSize({int fractionDigits = 2}) {
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    double size = toDouble();
    int i = 0;

    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }

    return '${size.toStringAsFixed(fractionDigits)} ${suffixes[i]}';
  }
}

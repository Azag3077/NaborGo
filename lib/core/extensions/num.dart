extension DoubleUtils on num {
  String delimitate([int dp = 0]) {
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
      '$currency${delimitate(dp)}';
}

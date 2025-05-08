extension AbbreviatedInt on int {
  bool _isTruncated(double n) => n.truncateToDouble() == n;

  String toAbbrStr() {
    if (this < 1000) return toString();

    if (this < 1000000) {
      double result = this / 1000;
      return '${result.toStringAsFixed(_isTruncated(result) ? 0 : 1)}k';
    }

    double result = this / 1000000;
    return '${result.toStringAsFixed(_isTruncated(result) ? 0 : 1)}M';
  }
}

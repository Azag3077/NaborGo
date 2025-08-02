extension AbbreviatedInt on int {
  String _abbr(int n, String suffix) {
    final parts = (this / n).toString().split('.');
    final result = parts.first;
    final fraction = parts.last;

    if (int.parse(fraction) == 0) return '$result$suffix';

    if (parts.last.length == 1) return '$result.$fraction$suffix';

    return '$result.${fraction.split('').first}$suffix+';
  }

  String get abbr {
    if (this < 1_000) return toString();

    if (this < 1_000_000) return _abbr(1_000, 'k');

    if (this < 1_000_000_000) return _abbr(1_000_000, 'M');

    if (this < 1_000_000_000_000) return _abbr(1_000_000_000, 'B');

    return _abbr(1_000_000_000_000, 'T');
  }
}

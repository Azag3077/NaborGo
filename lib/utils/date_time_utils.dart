/// Lightweight, defensive DateTime parsing helpers used across the app.
///
/// These helpers try a couple of common ISO variants and avoid throwing when
/// input is null or malformed. Consumers can choose a nullable result
/// (`parseUtcNullable`) or a non-null fallback (`parseUtcSafe`).
DateTime? parseUtcNullable(Object? raw) {
  if (raw == null) return null;
  final String s = raw.toString();
  if (s.isEmpty) return null;

  // Try direct parse (handles ISO strings with or without timezone). If that
  // fails, try appending a 'Z' in case the backend omitted the timezone.
  final DateTime? dt = DateTime.tryParse(s) ?? DateTime.tryParse('${s}Z');
  return dt?.toUtc();
}

DateTime parseUtcSafe(Object? raw) => parseUtcNullable(raw) ?? DateTime.now().toUtc();

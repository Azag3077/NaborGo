class Bank {
  const Bank({
    required this.code,
    required this.name,
  });

  final String code;
  final String name;

  factory Bank.fromEntry(MapEntry<dynamic, dynamic> entry) {
    return Bank(
      code: entry.key,
      name: entry.value,
    );
  }
}

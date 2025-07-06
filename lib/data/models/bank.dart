class Bank {
  const Bank({
    required this.id,
    required this.name,
    required this.code,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
    required this.longCode,
    required this.gateway,
    required this.payWithBank,
    required this.active,
    required this.country,
    required this.currency,
    required this.type,
    required this.isDeleted,
  });

  final int id;
  final String name;
  final String code;
  final String slug;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String longCode;
  final String gateway;
  final bool payWithBank;
  final bool active;
  final String country;
  final String currency;
  final String type;
  final bool isDeleted;

  factory Bank.fromJson(Map<String, dynamic> json) {
    return Bank(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      slug: json['slug'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      longCode: json[r'longcode'],
      gateway: json['gateway'],
      payWithBank: json['pay_with_bank'] == 1,
      active: json['active'] == 1,
      country: json['country'],
      currency: json['currency'],
      type: json['type'],
      isDeleted: json['is_deleted'] == 1,
    );
  }
}

class TransactionItem {
  const TransactionItem({
    required this.amount,
    required this.isCredit,
    required this.uniqueReference,
    this.date,
  });

  final num amount;
  final bool isCredit;
  final String uniqueReference;
  final DateTime? date;

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      amount: json['amount'],
      isCredit: json['isCredit'],
      uniqueReference: json['uniqueReference'],
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'isCredit': isCredit,
      'uniqueReference': uniqueReference,
      'date': date?.toIso8601String(),
    };
  }
}

class TransactionItem {
  const TransactionItem({
    required this.amount,
    required this.isCredit,
    required this.uniqueReference,
  });

  final num amount;
  final bool isCredit;
  final String uniqueReference;

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      amount: json['amount'],
      isCredit: json['isCredit'],
      uniqueReference: json['uniqueReference'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'isCredit': isCredit,
      'uniqueReference': uniqueReference,
    };
  }
}

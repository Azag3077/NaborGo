class Wallet {
  const Wallet({
    required this.balance,
    required this.transactions,
  });

  final num balance;
  final Transactions transactions;

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      balance: json['balance'],
      transactions: Transactions.fromJson(json['transactions']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'transactions': transactions.toJson(),
    };
  }
}

class Transactions {
  const Transactions({
    required this.totalCount,
    required this.data,
  });

  final int totalCount;
  final List<TransactionItem> data;

  factory Transactions.fromJson(Map<String, dynamic> json) {
    return Transactions(
      totalCount: json['totalCount'],
      data: (json['data'] as List<dynamic>)
          .map((e) => TransactionItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalCount': totalCount,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}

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

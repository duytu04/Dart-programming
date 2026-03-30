class FinancialDataException implements Exception {
  final String message;
  FinancialDataException(this.message);
  @override
  String toString() => "Lỗi dữ liệu: $message";
}

class User {
  final String id, name, email;
  User({required this.id, required this.name, required this.email});
  factory User.fromJson(Map<String, dynamic> json) {
    if (json['id'] == null || json['name'] == null) throw FinancialDataException("Thiếu field bắt buộc cho User");
    return User(id: json['id'], name: json['name'], email: json['email'] ?? "");
  }
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};
}

class Account {
  final String id, userId;
  final double balance;
  Account({required this.id, required this.userId, required this.balance});
  factory Account.fromJson(Map<String, dynamic> json) => 
    Account(id: json['id'], userId: json['userId'], balance: (json['balance'] as num).toDouble());
  Map<String, dynamic> toJson() => {'id': id, 'userId': userId, 'balance': balance};
}

class Transaction {
  final String id, accountId, type;
  final double amount;
  bool isAnomaly = false;
  String? anomalyReason;
  Transaction({required this.id, required this.accountId, required this.amount, required this.type});
  factory Transaction.fromJson(Map<String, dynamic> json) => 
    Transaction(id: json['id'], accountId: json['accountId'], amount: (json['amount'] as num).toDouble(), type: json['type']);
  Map<String, dynamic> toJson() => {
    'id': id, 'accountId': accountId, 'amount': amount, 'type': type,
    'isAnomaly': isAnomaly, if (anomalyReason != null) 'anomalyReason': anomalyReason
  };
}

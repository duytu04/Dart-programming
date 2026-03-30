import 'models.dart';

class FinancialProcessor {
  final List<User> users;
  final List<Account> accounts;
  final List<Transaction> allTransactions;

  FinancialProcessor(this.users, this.accounts, this.allTransactions);

  Map<String, dynamic> process(List<Map<String, dynamic>> errors) {
    List<Transaction> anomalies = [];
    Map<String, double> spendingByUser = {};
    
    Set<String> userIds = users.map((u) => u.id).toSet();
    List<Account> validAccounts = [];
    for (var acc in accounts) {
      if (!userIds.contains(acc.userId)) {
        errors.add({"entity": "Account", "error": "User ${acc.userId} không tồn tại", "data": acc.toJson()});
      } else {
        validAccounts.add(acc);
      }
    }

    Map<String, Account> accountMap = {for (var a in validAccounts) a.id: a};
    List<Transaction> validTxs = [];

    for (var tx in allTransactions) {
      var acc = accountMap[tx.accountId];
      if (acc == null) {
        errors.add({"entity": "Transaction", "error": "Tài khoản ${tx.accountId} không hợp lệ", "data": tx.toJson()});
        continue;
      }
      if (tx.amount <= 0) {
        errors.add({"entity": "Transaction", "error": "Số tiền không hợp lệ: ${tx.amount}", "data": tx.toJson()});
        continue;
      }

      if (tx.amount > acc.balance * 1.5) {
        tx.isAnomaly = true;
        tx.anomalyReason = "Vượt 150% số dư (Số dư: ${acc.balance})";
      }
      if (tx.isAnomaly) anomalies.add(tx);
      
      spendingByUser[acc.userId] = (spendingByUser[acc.userId] ?? 0) + tx.amount;
      validTxs.add(tx);
    }

    Set<String> highRiskUsers = anomalies.map((a) => accountMap[a.accountId]?.userId ?? "").where((id) => id.isNotEmpty).toSet();
    spendingByUser.forEach((uid, total) { if (total > 5000) highRiskUsers.add(uid); });

    return {
      "summary": {
        "validTransactions": validTxs.length,
        "errors": errors.length
      },
      "anomalies": anomalies.map((a) => a.toJson()).toList(),
      "spendingPerUser": spendingByUser,
      "highRiskUsers": highRiskUsers.toList(),
      "errorLogs": errors
    };
  }
}

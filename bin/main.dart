import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../lib/models.dart';
import '../lib/processor.dart';

void main() async {
  final usersPath = p.join('data', 'users.json');
  final accountsPath = p.join('data', 'accounts.json');
  final txPath = p.join('data', 'transactions.json');

  List<dynamic> usersRaw = jsonDecode(await File(usersPath).readAsString());
  List<dynamic> accountsRaw = jsonDecode(await File(accountsPath).readAsString());
  List<dynamic> txRaw = jsonDecode(await File(txPath).readAsString());

  List<User> users = [];
  List<Account> accounts = [];
  List<Transaction> transactions = [];
  List<Map<String, dynamic>> errorsList = [];

  for (var item in usersRaw) {
    try {
      users.add(User.fromJson(item));
    } catch (e) {
      errorsList.add({"entity": "User", "error": e.toString(), "data": item});
    }
  }

  for (var item in accountsRaw) {
    try {
      accounts.add(Account.fromJson(item));
    } catch (e) {
      errorsList.add({"entity": "Account", "error": e.toString(), "data": item});
    }
  }

  for (var item in txRaw) {
    try {
      transactions.add(Transaction.fromJson(item));
    } catch (e) {
      errorsList.add({"entity": "Transaction", "error": e.toString(), "data": item});
    }
  }

  final processor = FinancialProcessor(users, accounts, transactions);
  final result = processor.process(errorsList);

  await File('report.json').writeAsString(JsonEncoder.withIndent('  ').convert(result));
  print("Hoàn tất! Kết quả tại: report.json");
}

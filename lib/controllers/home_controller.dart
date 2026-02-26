import 'package:get/get.dart';
import '../services/database_service.dart';
import '../models/transaction_model.dart';
import '../services/currency_service.dart';

class HomeController extends GetxController {
  final DatabaseService _db = DatabaseService();
  var transactions = <TransactionModel>[].obs;
  var totalBalance = 0.0.obs; // in USD
  var todaySpending = 0.0.obs; // in USD
  var monthlySpending = 0.0.obs; // in USD
  var recentTransactions = <TransactionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    transactions.value = await _db.getAllTransactions();
    calculateSummaries();
    updateRecent();
  }

  void calculateSummaries() {
    double balance = 0.0;
    double today = 0.0;
    double month = 0.0;
    final now = DateTime.now();
    final todayStr = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);

    for (var t in transactions) {
      double usdAmount = t.amountUsd + CurrencyService.rielToUsd(t.amountRiel);
      if (t.type == 'income') {
        balance += usdAmount;
      } else {
        balance -= usdAmount;
      }

      if (t.date.isAfter(todayStr.subtract(Duration(days: 1))) && t.type == 'expense') {
        today += usdAmount;
      }

      if (t.date.isAfter(monthStart.subtract(Duration(days: 1))) && t.type == 'expense') {
        month += usdAmount;
      }
    }
    totalBalance.value = balance;
    todaySpending.value = today;
    monthlySpending.value = month;
  }

  void updateRecent() {
    // Get last 5 transactions
    recentTransactions.value = transactions.take(5).toList();
  }
}
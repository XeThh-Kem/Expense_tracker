import 'package:get/get.dart';
import '../services/database_service.dart';
import '../models/transaction_model.dart';
import '../services/currency_service.dart';

class ReportController extends GetxController {
  final DatabaseService _db = DatabaseService();
  var transactions = <TransactionModel>[].obs;

  // Data for pie chart (spending by category)
  var categorySpending = <Map<String, dynamic>>[].obs;

  // Data for bar chart (income vs expense per month)
  var monthlyIncome = <double>[].obs;
  var monthlyExpense = <double>[].obs;
  var monthLabels = <String>[].obs;

  // Data for line chart (daily trends for current month)
  var dailyExpense = <double>[].obs;
  var dailyIncome = <double>[].obs;
  var dayLabels = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    transactions.value = await _db.getAllTransactions();
    preparePieData();
    prepareBarData();
    prepareLineData();
  }

  void preparePieData() {
    Map<int, double> spendingByCategory = {};
    for (var t in transactions.where((t) => t.type == 'expense')) {
      double total = t.amountUsd + CurrencyService.rielToUsd(t.amountRiel);
      if (t.categoryId != null) {
        spendingByCategory[t.categoryId!] = (spendingByCategory[t.categoryId!] ?? 0) + total;
      }
    }
    // Convert to list for chart (will need category names; we might fetch categories separately)
    // For now, store raw data; we'll resolve names in view using category service.
    categorySpending.value = spendingByCategory.entries.map((e) => {'categoryId': e.key, 'amount': e.value}).toList();
  }

  void prepareBarData() {
    // Group by month (last 6 months)
    Map<String, Map<String, double>> monthlyData = {};
    for (var t in transactions) {
      String monthKey = '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
      double amount = t.amountUsd + CurrencyService.rielToUsd(t.amountRiel);
      if (!monthlyData.containsKey(monthKey)) {
        monthlyData[monthKey] = {'income': 0, 'expense': 0};
      }
      monthlyData[monthKey]![t.type] = (monthlyData[monthKey]![t.type] ?? 0) + amount;
    }

    // Sort months
    var sortedMonths = monthlyData.keys.toList()..sort();
    monthLabels.value = sortedMonths;
    monthlyIncome.value = sortedMonths.map((m) => monthlyData[m]!['income'] ?? 0.0).toList();
    monthlyExpense.value = sortedMonths.map((m) => monthlyData[m]!['expense'] ?? 0.0).toList();
  }

  void prepareLineData() {
    // Daily for current month
    DateTime now = DateTime.now();
    int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    dailyExpense.value = List.filled(daysInMonth, 0.0);
    dailyIncome.value = List.filled(daysInMonth, 0.0);

    for (var t in transactions) {
      if (t.date.year == now.year && t.date.month == now.month) {
        int dayIndex = t.date.day - 1;
        double amount = t.amountUsd + CurrencyService.rielToUsd(t.amountRiel);
        if (t.type == 'expense') {
          dailyExpense[dayIndex] += amount;
        } else {
          dailyIncome[dayIndex] += amount;
        }
      }
    }

    dayLabels.value = List.generate(daysInMonth, (i) => '${i+1}');
  }
}
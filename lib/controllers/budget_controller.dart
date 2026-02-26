import 'package:get/get.dart';
import '../services/database_service.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../services/currency_service.dart';
import 'home_controller.dart';
class BudgetController extends GetxController {
  final DatabaseService _db = DatabaseService();
  var budgets = <BudgetModel>[].obs;
  var categories = <CategoryModel>[].obs;
  var selectedMonth = DateTime.now().obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    categories.value = await _db.getAllCategories();
    await loadBudgetsForMonth();
  }

  Future<void> loadBudgetsForMonth() async {
    String monthKey = '${selectedMonth.value.year}-${selectedMonth.value.month.toString().padLeft(2, '0')}';
    budgets.value = await _db.getAllBudgetsForMonth(monthKey);
  }

  Future<void> setBudgetForCategory(CategoryModel category, double usdAmount, int rielAmount) async {
    String monthKey = '${selectedMonth.value.year}-${selectedMonth.value.month.toString().padLeft(2, '0')}';
    BudgetModel budget = BudgetModel(
      categoryId: category.id!,
      amountUsd: usdAmount,
      amountRiel: rielAmount,
      month: monthKey,
    );
    await _db.setBudget(budget);
    await loadBudgetsForMonth();
    Get.snackbar('Success', 'Budget set for ${category.name}');
  }

  // Get spent amount for a category in current month (using transactions from HomeController)
  double getSpentForCategory(int categoryId) {
    final homeCtrl = Get.find<HomeController>();
    double spent = 0.0;
    for (var t in homeCtrl.transactions) {
      if (t.type == 'expense' && t.categoryId == categoryId) {
        DateTime now = DateTime.now();
        if (t.date.year == now.year && t.date.month == now.month) {
          spent += t.amountUsd + CurrencyService.rielToUsd(t.amountRiel);
        }
      }
    }
    return spent;
  }
}
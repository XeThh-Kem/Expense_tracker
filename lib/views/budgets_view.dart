import 'package:expense_tracker/models/category_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/budget_controller.dart';
import '../services/currency_service.dart';

class BudgetsView extends GetView<BudgetController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Budgets'),
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: _selectMonth,
          ),
        ],
      ),
      body: Obx(() {
        return ListView.builder(
          itemCount: controller.categories.where((c) => c.type == 'expense').length,
          itemBuilder: (context, index) {
            var category = controller.categories.where((c) => c.type == 'expense').toList()[index];
            var budget = controller.budgets.firstWhereOrNull((b) => b.categoryId == category.id);
            double spent = controller.getSpentForCategory(category.id!);
            double budgetAmount = budget != null ? (budget.amountUsd + CurrencyService.rielToUsd(budget.amountRiel)) : 0;
            double progress = budgetAmount > 0 ? spent / budgetAmount : 0;
            return Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                title: Text(category.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(value: progress.clamp(0.0, 1.0), backgroundColor: Colors.grey[300], valueColor: AlwaysStoppedAnimation(progress > 1 ? Colors.red : Colors.green)),
                    SizedBox(height: 4),
                    Text('Spent: ${CurrencyService.formatUsd(spent)} / Budget: ${CurrencyService.formatUsd(budgetAmount)}'),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () => _showSetBudgetDialog(category),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  void _selectMonth() async {
    DateTime? picked = await showDatePicker(
      context: Get.context!,
      initialDate: controller.selectedMonth.value,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null) {
      controller.selectedMonth.value = picked;
      controller.loadBudgetsForMonth();
    }
  }

  void _showSetBudgetDialog(CategoryModel category) {
    double usdAmount = 0;
    int rielAmount = 0;
    Get.defaultDialog(
      title: 'Set Budget for ${category.name}',
      content: Column(
        children: [
          TextField(
            decoration: InputDecoration(labelText: 'Amount (USD)'),
            keyboardType: TextInputType.number,
            onChanged: (v) => usdAmount = double.tryParse(v) ?? 0,
          ),
          TextField(
            decoration: InputDecoration(labelText: 'Amount (Riel)'),
            keyboardType: TextInputType.number,
            onChanged: (v) => rielAmount = int.tryParse(v) ?? 0,
          ),
        ],
      ),
      onConfirm: () {
        if (usdAmount > 0 || rielAmount > 0) {
          controller.setBudgetForCategory(category, usdAmount, rielAmount);
        }
        Get.back();
      },
    );
  }
}
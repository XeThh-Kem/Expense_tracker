import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/transaction_controller.dart';
import '../models/category_model.dart';

import '../models/transaction_model.dart';
class AddTransactionView extends GetView<TransactionController> {
  final TransactionModel? transaction;

  AddTransactionView({this.transaction});

  @override
  Widget build(BuildContext context) {
    // If editing, load data
    if (transaction != null) {
      controller.loadTransactionForEdit(transaction!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(transaction == null ? 'Add Transaction' : 'Edit Transaction'),
      ),
      body: Obx(() {
        return Padding(
          padding: EdgeInsets.all(16),
          child: Form(
            child: Column(
              children: [
                // Type switcher (income/expense)
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('Income'),
                        value: 'income',
                        groupValue: controller.transactionType.value,
                        onChanged: (v) => controller.setTransactionType(v!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text('Expense'),
                        value: 'expense',
                        groupValue: controller.transactionType.value,
                        onChanged: (v) => controller.setTransactionType(v!),
                      ),
                    ),
                  ],
                ),
                // Amount fields (USD and Riel)
                TextFormField(
                  decoration: InputDecoration(labelText: 'Amount (USD)'),
                  keyboardType: TextInputType.number,
                  onChanged: controller.setAmountUsd,
                  initialValue: controller.amountUsd.value == 0 ? '' : controller.amountUsd.value.toString(),
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: 'Amount (Riel)'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => controller.setAmountRiel(v),
                  initialValue: controller.amountRiel.value == 0 ? '' : controller.amountRiel.value.toString(),
                ),
                // Category dropdown (for expense only)
                if (controller.transactionType.value == 'expense')
                  DropdownButtonFormField<CategoryModel>(
                    decoration: InputDecoration(labelText: 'Category'),
                    value: controller.selectedCategory.value,
                    items: controller.categories
                        .where((c) => c.type == 'expense')
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (c) => controller.setCategory(c!),
                  ),
                // Payment method dropdown
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(labelText: 'Payment Method'),
                  value: controller.paymentMethod.value.isEmpty ? null : controller.paymentMethod.value,
                  items: ['Cash', 'ABA Bank', 'Wing', 'Credit Card', 'Pi Pay']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) => controller.setPaymentMethod(v!),
                ),
                // Note
                TextFormField(
                  decoration: InputDecoration(labelText: 'Note'),
                  onChanged: controller.setNote,
                  initialValue: controller.note.value,
                ),
                // Date picker
                ListTile(
                  title: Text('Date: ${controller.selectedDate.value.toLocal()}'.split(' ')[0]),
                  trailing: Icon(Icons.calendar_today),
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: controller.selectedDate.value,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) controller.setDate(picked);
                  },
                ),
                Spacer(),
                ElevatedButton(
                  onPressed: () => controller.saveTransaction(existing: transaction),
                  child: Text(transaction == null ? 'Add' : 'Update'),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
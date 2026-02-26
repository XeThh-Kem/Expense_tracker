import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/transaction_model.dart';
import '../services/currency_service.dart';
import '../controllers/transaction_controller.dart';
import '../views/add_transaction_view.dart';
import '../controllers/home_controller.dart';
class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;

  TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.type == 'income' ? Colors.green : Colors.red,
          child: Icon(transaction.type == 'income' ? Icons.arrow_upward : Icons.arrow_downward, color: Colors.white),
        ),
        title: Text(transaction.note ?? (transaction.type == 'income' ? 'Income' : 'Expense')),
        subtitle: Text(CurrencyService.fomatDual(transaction.amountRiel, transaction.amountUsd)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () => Get.to(() => AddTransactionView(transaction: transaction)),
            ),
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () async {
                // Show confirmation dialog
                Get.defaultDialog(
                  title: 'Delete',
                  middleText: 'Are you sure?',
                  onConfirm: () async {
                    await Get.find<TransactionController>().deleteTransaction(transaction.id!);
                    Get.find<HomeController>().loadData();
                    Get.back();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
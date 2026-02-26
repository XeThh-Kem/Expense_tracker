import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';

import '../widgets/transaction_card.dart';
import 'add_transaction_view.dart';
import 'reports_view.dart';
import 'budgets_view.dart';
import '../services/currency_service.dart';

class HomeView extends GetView<HomeController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('MoneyKH'),
        actions: [
          IconButton(
            icon: Icon(Icons.pie_chart),
            onPressed: () => Get.to(() => ReportsView()),
          ),
          IconButton(
            icon: Icon(Icons.account_balance_wallet),
            onPressed: () => Get.to(() => BudgetsView()),
          ),
        ],
      ),
      body: Obx(() {
        return SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Balance Card
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Balance', style: TextStyle(color: Colors.grey)),
                      Text(
                        CurrencyService.formatUsd(controller.totalBalance.value),
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSummaryItem('Today', controller.todaySpending.value, Colors.red),
                          _buildSummaryItem('This Month', controller.monthlySpending.value, Colors.orange),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              // Recent Transactions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () {
                      // Navigate to full transaction list (not implemented)
                    },
                    child: Text('See All'),
                  ),
                ],
              ),
              SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: controller.recentTransactions.length,
                itemBuilder: (context, index) {
                  return TransactionCard(transaction: controller.recentTransactions[index]);
                },
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => AddTransactionView()),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryItem(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey)),
        Text(
          CurrencyService.formatUsd(amount),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
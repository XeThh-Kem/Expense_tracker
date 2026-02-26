import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/report_controller.dart';

import '../services/database_service.dart';
import '../models/category_model.dart';
import 'package:fl_chart/fl_chart.dart';

class ReportsView extends GetView<ReportController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reports')),
      body: Obx(() {
        return SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Text('Spending by Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Container(
                height: 250,
                child: PieChart(
                  PieChartData(
                    sections: _buildPieSections(),
                    centerSpaceRadius: 40,
                  ),
                ),
              ),
              Divider(),
              Text('Monthly Income vs Expense', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Container(
                height: 250,
                child: BarChart(
                  BarChartData(
                    barGroups: _buildBarGroups(),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 && value.toInt() < controller.monthLabels.length) {
                              return Text(controller.monthLabels[value.toInt()].substring(5));
                            }
                            return Text('');
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Divider(),
              Text('Daily Trends (Current Month)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Container(
                height: 250,
                child: LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: _buildLineSpots(controller.dailyExpense),
                        isCurved: true,
                        color: Colors.red,
                        barWidth: 2,
                      ),
                      LineChartBarData(
                        spots: _buildLineSpots(controller.dailyIncome),
                        isCurved: true,
                        color: Colors.green,
                        barWidth: 2,
                      ),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            int day = value.toInt() + 1;
                            if (day <= controller.dayLabels.length) return Text('$day');
                            return Text('');
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    // We need category names and colors. Let's fetch categories once.
    List<CategoryModel> categories = [];
    DatabaseService().getAllCategories().then((value) => categories = value);
    // For now, assign random colors based on categoryId.
    return controller.categorySpending.map((item) {
      int catId = item['categoryId'];
      double amount = item['amount'];
      // Find category color (default)
      Color color = Colors.primaries[catId % Colors.primaries.length];
      String categoryName = categories.firstWhereOrNull((c) => c.id == catId)?.name ?? 'Other';
      return PieChartSectionData(
        value: amount,
        title: '${amount.toStringAsFixed(0)}\$',
        color: color,
        radius: 100,
        titleStyle: TextStyle(fontSize: 12, color: Colors.white),
        badgeWidget: Text(categoryName, style: TextStyle(fontSize: 10)),
      );
    }).toList();
  }

  List<BarChartGroupData> _buildBarGroups() {
    return List.generate(controller.monthLabels.length, (i) {
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(toY: controller.monthlyIncome[i], color: Colors.green, width: 10),
          BarChartRodData(toY: controller.monthlyExpense[i], color: Colors.red, width: 10),
        ],
      );
    });
  }

  List<FlSpot> _buildLineSpots(RxList<double> data) {
    return List.generate(data.length, (i) => FlSpot(i.toDouble(), data[i]));
  }
}
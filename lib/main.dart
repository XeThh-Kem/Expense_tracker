import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/home_controller.dart';
import 'views/home_view.dart';
import 'controllers/budget_controller.dart';
import 'controllers/report_controller.dart';
import 'controllers/transaction_controller.dart';
void main() {
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MoneyKH',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomeView(),
      initialBinding: BindingsBuilder(() {
        Get.put(HomeController());
        Get.lazyPut(() => TransactionController());
        Get.lazyPut(() => ReportController());
        Get.lazyPut(() => BudgetController());
      }),
    );
  }
}

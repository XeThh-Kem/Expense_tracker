import 'package:get/get.dart';
import '../services/database_service.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import 'home_controller.dart';
class TransactionController extends GetxController {
  final DatabaseService _db = DatabaseService();
  var categories = <CategoryModel>[].obs;//បញ្ជីនៃប្រភេទទាំងអស់ (ចំណូល និងចំណាយ) ដែលបានផ្ទុកពីមូលដ្ឋានទិន្នន័យ។
  var selectedCategory = Rxn<CategoryModel>(); //ប្រភេទ​ដែល​បាន​ជ្រើសរើស​សម្រាប់​ប្រតិបត្តិការ (អាច​ទុក​ជា​មោឃៈ​បាន)។
  var amountUsd = 0.0.obs;  //ចំនួនទឹកប្រាក់ជា USD ដែលបានបញ្ចូលដោយអ្នកប្រើប្រាស់។
  var amountRiel = 0.obs; // 	Amount in Riel (store as integer, smallest unit).
  var paymentMethod = ''.obs; //	Selected payment method (e.g., "Cash", "ABA").
  var note = ''.obs;  //description
  var selectedDate = DateTime.now().obs; //កាលបរិច្ឆេទនៃប្រតិបត្តិការ
  var transactionType = 'expense'.obs; // 'income' or 'expense'
   ///Rxn ត្រូវបានប្រើសម្រាប់តម្លៃដែលអាចទុកជាមោឃៈបាន។
   /// RxList, RxDouble ជាដើម ត្រូវបានប្រើសម្រាប់តម្លៃបឋម ឬបញ្ជីដែលមិនអាចទុកជាមោឃៈបាន។
  @override
  void onInit() {
    super.onInit();  //onInit() Lifecycle Method
    loadCategories(); //នៅពេលដែល controller ត្រូវបាន initialize វានឹងផ្ទុក categories ទាំងអស់ពី database ភ្លាមៗដោយប្រើ loadCategories() ដូច្នេះពួកវារួចរាល់នៅពេលដែលអ្នកប្រើប្រាស់បើក form។
  }
  //ទាញយក​ប្រភេទ​ទាំងអស់ (ទាំង​ចំណូល និង​ចំណាយ) តាមរយៈ DatabaseService ហើយ​ចាត់តាំង​ពួកវា​ទៅក្នុង​បញ្ជី​ប្រភេទ​ដែល​អាច​សង្កេតឃើញ។
  Future<void> loadCategories() async {
    categories.value = await _db.getAllCategories();
  }
//Updates the transaction(ប្រតិបត្តិការ) type (income/expense) and resets the selected category because categories are type-specific.
  void setTransactionType(String type) {
    transactionType.value = type;
    selectedCategory.value = null; // Clear category when switching type
  }
//Sets the chosen category.
   void setCategory(CategoryModel category) {
    selectedCategory.value = category;
  }
//ញែក​ការ​បញ្ចូល​ខ្សែអក្សរ​ទៅ​ជា​ប្រភេទ​លេខ​សមស្រប។ ប្រសិនបើ​ការ​ញែក​បរាជ័យ កំណត់​លំនាំដើម​ទៅ 0.0 ឬ 0។
  void setAmountUsd(String value) {
    amountUsd.value = double.tryParse(value) ?? 0.0;
  }
  void setAmountRiel(String value) {
    amountRiel.value = int.tryParse(value) ?? 0;
  }
//Simple setters for other form fields.
  void setPaymentMethod(String method) {
    paymentMethod.value = method;
  }

  void setNote(String value) {
    note.value = value;
  }

  void setDate(DateTime date) {
    selectedDate.value = date;
  }
// Inside TransactionController
Future<void> deleteTransaction(int id) async {
  await _db.deleteTransaction(id);
  // Optionally refresh home data
  Get.find<HomeController>().loadData();
}
//Validation: Ensures at least one amount field is non-zero; for expenses, a category must be selected.
  Future<void> saveTransaction({TransactionModel? existing}) async {
    if (amountUsd.value == 0 && amountRiel.value == 0) {
      Get.snackbar('Error', 'Please enter an amount');
      return;
    }
    if (selectedCategory.value == null && transactionType.value == 'expense') {
      Get.snackbar('Error', 'Please select a category');
      return;
    }
    final transaction = TransactionModel(
      id: existing?.id,
      type: transactionType.value,
      amountUsd: amountUsd.value,
      amountRiel: amountRiel.value,
      categoryId: selectedCategory.value?.id,
      paymentMethod: paymentMethod.value.isEmpty ? null : paymentMethod.value,
      note: note.value.isEmpty ? null : note.value,
      date: selectedDate.value,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    if (existing == null) {
      await _db.insertTransaction(transaction);
    } else {
      await _db.updateTransaction(transaction);
    }

    Get.back(result: true);
    Get.find<HomeController>().loadData();
  }
//Prepares the controller’s state with the data of an existing transaction so the form can be populated for editing.
  void loadTransactionForEdit(TransactionModel t) {
    transactionType.value = t.type;
    amountUsd.value = t.amountUsd;
    amountRiel.value = t.amountRiel;
    selectedCategory.value = categories.firstWhereOrNull((c) => c.id == t.categoryId);
    paymentMethod.value = t.paymentMethod ?? '';
    note.value = t.note ?? '';
    selectedDate.value = t.date;
  }
}
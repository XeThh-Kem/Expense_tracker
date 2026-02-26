class BudgetModel {
  int? id;
  int categoryId;
  double amountUsd;
  int amountRiel;
  String month;

  BudgetModel({
    this.id,
    required this.categoryId,
    required this.amountUsd,
    required this.amountRiel,
    required this.month,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'amount_usd': amountUsd,
      'amount_riel': amountRiel,
      'month': month,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'],
      categoryId: map['category_id'],
      amountUsd: map['amount_usd'],
      amountRiel: map['amount_riel'],
      month: map['month'],
    );
  }
}

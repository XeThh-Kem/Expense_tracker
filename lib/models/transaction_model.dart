class TransactionModel {
  int? id;
  String type; // 'income' or 'expense'
  double amountUsd;
  int amountRiel; // store in Riel (smallest unit)
  int? categoryId;
  String? note;
  String? paymentMethod; // 'Cash', 'ABA', 'Wing', etc.
  DateTime date;
  DateTime createdAt;

  TransactionModel({
    this.id,
    required this.type,
    required this.amountUsd,
    required this.amountRiel,
    this.categoryId,
    this.note,
    this.paymentMethod,
    required this.date,
    required this.createdAt,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'amount_usd': amountUsd,
      'amount_riel': amountRiel,
      'category_id': categoryId,
      'note': note,
      'payment_method': paymentMethod,
      'date': date.toIso8601String(),
      'create_at': createdAt.toIso8601String(),
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id : map['id'],
      type: map['type'],
      amountUsd: map['amount_usd'],
      amountRiel: map['amount_riel'],
      categoryId: map['category_id'],
      note: map['note'],
      paymentMethod: map['payment_method'],
      date: DateTime.parse(map['date']),
      createdAt: DateTime.parse(map['create_at']),
    );
  }
}

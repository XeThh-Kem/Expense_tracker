import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _intDB();
    return _database!;
  }

  Future<Database> _intDB() async {
    String path = join(await getDatabasesPath(), 'moneykh.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // Create categories table
    await db.execute('''
      create table categories (
        id integer primary key autoincrement, 
        name text not null,
        icon text, 
        color integer,
        type text not null
      )
''');
    // Create transactions table
    await db.execute('''
      create table transactions (
        id integer primary key autoincrement,
        type text not null,
        amount_usd real not null,
        amount_riel integer not null,
        category_id integer ,
        payment_method text,
        note text , 
        date text not null,
        created_at text not null,
        FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE SET NULL
      )
''');
    // Create budgets table
    await db.execute('''
      Create table budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER UNIQUE NOT NULL,
        amount_usd REAL NOT NULL,
        amount_riel INTEGER NOT NULL,
        month TEXT NOT NULL,
        FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE CASCADE
      ) 
''');
    // Insert default categories
    await _insertDefaultCategories(db);
  }

  Future _insertDefaultCategories(Database db) async {
    List<Map<String, dynamic>> defaultCategories = [
      {
        'name': 'Food',
        'icon': 'Icons.restaurant',
        'color': 0xFFFF5722,
        'type': 'expense',
      },
      {
        'name': 'Transport',
        'icon': 'Icons.directions_car',
        'color': 0xFF2196F3,
        'type': 'expense',
      },
      {
        'name': 'Shopping',
        'icon': 'Icons.shopping_cart',
        'color': 0xFF4CAF50,
        'type': 'expense',
      },
      {
        'name': 'Entertainment',
        'icon': 'Icons.movie',
        'color': 0xFF9C27B0,
        'type': 'expense',
      },
      {
        'name': 'Bills',
        'icon': 'Icons.receipt',
        'color': 0xFFFFC107,
        'type': 'expense',
      },
      {
        'name': 'Health',
        'icon': 'Icons.local_hospital',
        'color': 0xFFE91E63,
        'type': 'expense',
      },
      {
        'name': 'Education',
        'icon': 'Icons.school',
        'color': 0xFF3F51B5,
        'type': 'expense',
      },
      {
        'name': 'Salary',
        'icon': 'Icons.work',
        'color': 0xFF009688,
        'type': 'income',
      },
      {
        'name': 'Business',
        'icon': 'Icons.business_center',
        'color': 0xFF795548,
        'type': 'income',
      },
      {
        'name': 'Other',
        'icon': 'Icons.category',
        'color': 0xFF607D8B,
        'type': 'expense',
      },
    ];
    for (var cat in defaultCategories) {
      await db.insert('categories', cat);
    }
  }

  // ---------- CRUD for Transactions ----------
  Future<int> insertTransaction(TransactionModel transaction) async {
    Database db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => TransactionModel.fromMap(maps[i]));
  }
   Future<int> updateTransaction(TransactionModel transaction) async {
    Database db = await database;
    return await db.update('transactions', transaction.toMap(), where: 'id = ?', whereArgs: [transaction.id]);
  }
   Future<int> deleteTransaction(int id) async {
    Database db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- CRUD for Categories ----------
  Future<List<CategoryModel>> getCategoriesByType(String type) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories', where: 'type = ?', whereArgs: [type]);
    return List.generate(maps.length, (i) => CategoryModel.fromMap(maps[i]));
  }

  Future<List<CategoryModel>> getAllCategories() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => CategoryModel.fromMap(maps[i]));
  }

  // ---------- CRUD for Budgets ----------
  Future<int> setBudget(BudgetModel budget) async {
    Database db = await database;
    // Upsert: replace if exists for same category & month
    return await db.insert('budgets', budget.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<BudgetModel?> getBudgetForCategory(int categoryId, String month) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('budgets',
        where: 'category_id = ? AND month = ?', whereArgs: [categoryId, month]);
    if (maps.isNotEmpty) return BudgetModel.fromMap(maps.first);
    return null;
  }

  Future<List<BudgetModel>> getAllBudgetsForMonth(String month) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('budgets', where: 'month = ?', whereArgs: [month]);
    return List.generate(maps.length, (i) => BudgetModel.fromMap(maps[i]));
  }
}

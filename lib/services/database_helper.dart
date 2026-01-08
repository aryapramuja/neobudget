import 'package:sqflite/sqflite.dart' as sqlite;
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/transaction.dart' as trans;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sqlite.Database? _database;

  DatabaseHelper._init();

  Future<sqlite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<sqlite.Database> _initDatabase() async {
    try {
      final dbPath = await sqlite.getDatabasesPath();
      final path = join(dbPath, 'neobudget.db');
      
      return await sqlite.openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
      );
    } catch (e) {
      throw Exception('Failed to initialize database: $e');
    }
  }

  Future<void> _createDatabase(sqlite.Database db, int version) async {
    try {
      // Create users table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          profile_image TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      // Create transactions table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS transactions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          amount REAL NOT NULL,
          type TEXT NOT NULL,
          category TEXT NOT NULL,
          description TEXT,
          date TEXT NOT NULL,
          user_id INTEGER NOT NULL,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      // Insert demo user if not exists
      final demoUserExists = await db.rawQuery(
        'SELECT COUNT(*) as count FROM users WHERE email = ?',
        ['demo@neobudget.com']
      );
      
      if ((demoUserExists.first['count'] as int) == 0) {
        await db.insert('users', {
          'name': 'Demo User',
          'email': 'demo@neobudget.com',
          'password': 'demo123',
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Failed to create database: $e');
    }
  }

  // User CRUD operations
  Future<int> insertUser(User user) async {
    final db = await database;
    try {
      return await db.insert('users', user.toMap());
    } catch (e) {
      throw Exception('Failed to insert user: $e');
    }
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );
      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Future<User?> getUserById(int id) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user by id: $e');
    }
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    try {
      return await db.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // Transaction CRUD operations
  Future<int> insertTransaction(trans.Transaction transaction) async {
    final db = await database;
    try {
      return await db.insert('transactions', transaction.toMap());
    } catch (e) {
      throw Exception('Failed to insert transaction: $e');
    }
  }

  Future<List<trans.Transaction>> getTransactionsByUser(int userId) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'transactions',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'date DESC',
      );
      return List.generate(maps.length, (i) => trans.Transaction.fromMap(maps[i]));
    } catch (e) {
      throw Exception('Failed to get transactions: $e');
    }
  }

  Future<List<trans.Transaction>> getTransactionsByDateRange(
    int userId, 
    DateTime start, 
    DateTime end
  ) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'transactions',
        where: 'user_id = ? AND date BETWEEN ? AND ?',
        whereArgs: [
          userId, 
          start.toIso8601String(), 
          end.toIso8601String()
        ],
        orderBy: 'date DESC',
      );
      return List.generate(maps.length, (i) => trans.Transaction.fromMap(maps[i]));
    } catch (e) {
      throw Exception('Failed to get transactions by date range: $e');
    }
  }

  Future<trans.Transaction?> getTransactionById(int id) async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> maps = await db.query(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        return trans.Transaction.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get transaction by id: $e');
    }
  }

  Future<int> updateTransaction(trans.Transaction transaction) async {
    final db = await database;
    try {
      return await db.update(
        'transactions',
        transaction.toMap(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
    } catch (e) {
      throw Exception('Failed to update transaction: $e');
    }
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    try {
      return await db.delete(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete transaction: $e');
    }
  }

  Future<double> getTotalIncome(int userId) async {
    final db = await database;
    try {
      final result = await db.rawQuery(
        'SELECT SUM(amount) as total FROM transactions WHERE user_id = ? AND type = "income"',
        [userId],
      );
      return (result.first['total'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      throw Exception('Failed to get total income: $e');
    }
  }

  Future<double> getTotalExpense(int userId) async {
    final db = await database;
    try {
      final result = await db.rawQuery(
        'SELECT SUM(amount) as total FROM transactions WHERE user_id = ? AND type = "expense"',
        [userId],
      );
      return (result.first['total'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      throw Exception('Failed to get total expense: $e');
    }
  }

  Future<double> getTotalBalance(int userId) async {
    try {
      final totalIncome = await getTotalIncome(userId);
      final totalExpense = await getTotalExpense(userId);
      return totalIncome - totalExpense;
    } catch (e) {
      throw Exception('Failed to get total balance: $e');
    }
  }

  Future<Map<String, double>> getCategoryExpenses(int userId) async {
    final db = await database;
    try {
      final result = await db.rawQuery(
        'SELECT category, SUM(amount) as total FROM transactions WHERE user_id = ? AND type = "expense" GROUP BY category',
        [userId],
      );
      
      final Map<String, double> categoryExpenses = {};
      for (final row in result) {
        categoryExpenses[row['category'] as String] = (row['total'] as num).toDouble();
      }
      
      return categoryExpenses;
    } catch (e) {
      throw Exception('Failed to get category expenses: $e');
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
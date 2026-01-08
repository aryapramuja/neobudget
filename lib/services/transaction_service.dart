import '../services/database_helper.dart';
import '../models/transaction.dart';

class TransactionService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  static final TransactionService instance = TransactionService._internal();

  TransactionService._internal();

  Future<int> addTransaction(Transaction transaction) async {
    return await _dbHelper.insertTransaction(transaction);
  }

  Future<List<Transaction>> getUserTransactions(int userId) async {
    return await _dbHelper.getTransactionsByUser(userId);
  }

  Future<List<Transaction>> getRecentTransactions(int userId, {int limit = 5}) async {
    final transactions = await _dbHelper.getTransactionsByUser(userId);
    return transactions.take(limit).toList();
  }

  Future<Transaction?> getTransaction(int id) async {
    return await _dbHelper.getTransactionById(id);
  }

  Future<int> updateTransaction(Transaction transaction) async {
    return await _dbHelper.updateTransaction(transaction);
  }

  Future<int> deleteTransaction(int id) async {
    return await _dbHelper.deleteTransaction(id);
  }

  Future<Map<String, dynamic>> getFinancialSummary(
    int userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      List<Transaction> transactions;

      if (startDate != null && endDate != null) {
        transactions = await _dbHelper.getTransactionsByDateRange(userId, startDate, endDate);
      } else {
        transactions = await _dbHelper.getTransactionsByUser(userId);
      }

      double totalIncome = 0;
      double totalExpense = 0;
      Map<String, double> categoryExpenses = {};

      for (var t in transactions) {
        if (t.type == 'income') {
          totalIncome += t.amount;
        } else {
          totalExpense += t.amount;
          categoryExpenses[t.category] = (categoryExpenses[t.category] ?? 0) + t.amount;
        }
      }

      double balance = totalIncome - totalExpense;

      return {
        'balance': balance,
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
        'categoryExpenses': categoryExpenses,
      };
    } catch (e) {
      throw Exception('Failed to get financial summary: $e');
    }
  }

  Future<List<Transaction>> getTransactionsByType(int userId, String type) async {
    final transactions = await _dbHelper.getTransactionsByUser(userId);
    return transactions.where((t) => t.type == type).toList();
  }

  Future<List<Transaction>> getTransactionsByCategory(int userId, String category) async {
    final transactions = await _dbHelper.getTransactionsByUser(userId);
    return transactions.where((t) => t.category == category).toList();
  }

  Future<List<Transaction>> getTransactionsByDate(int userId, DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return await _dbHelper.getTransactionsByDateRange(userId, start, end);
  }

  Future<List<Transaction>> getTransactionsByMonth(int userId, DateTime date) async {
    final start = DateTime(date.year, date.month, 1);
    final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);
    return await _dbHelper.getTransactionsByDateRange(userId, start, end);
  }
}

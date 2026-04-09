import 'package:uuid/uuid.dart';
import '../../domain/entities/expense.dart';
import '../models/expense_model.dart';

/// In-memory local data source (can be swapped for SQLite/Hive later)
class LocalExpenseDataSource {
  final List<ExpenseModel> _expenses = [];
  final Uuid _uuid = const Uuid();

  LocalExpenseDataSource() {
    _seedData();
  }

  void _seedData() {
    final now = DateTime.now();
    final samples = [
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Groceries',
        amount: 1850.00,
        category: 'Food',
        date: now.subtract(const Duration(days: 1)),
        note: 'Weekly grocery run',
      ),
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Uber Ride',
        amount: 320.00,
        category: 'Transport',
        date: now.subtract(const Duration(days: 2)),
      ),
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Netflix Subscription',
        amount: 649.00,
        category: 'Entertainment',
        date: now.subtract(const Duration(days: 3)),
      ),
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Electricity Bill',
        amount: 2100.00,
        category: 'Utilities',
        date: now.subtract(const Duration(days: 4)),
      ),
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Medicine',
        amount: 520.00,
        category: 'Health',
        date: now.subtract(const Duration(days: 5)),
      ),
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Zomato Order',
        amount: 450.00,
        category: 'Food',
        date: now.subtract(const Duration(days: 6)),
      ),
      ExpenseModel(
        id: _uuid.v4(),
        title: 'Amazon Shopping',
        amount: 3200.00,
        category: 'Shopping',
        date: now.subtract(const Duration(days: 7)),
      ),
    ];
    _expenses.addAll(samples);
  }

  Future<List<ExpenseModel>> getAllExpenses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_expenses.reversed.toList());
  }

  Future<void> addExpense(Expense expense) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _expenses.add(ExpenseModel.fromEntity(expense));
  }

  Future<void> deleteExpense(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _expenses.removeWhere((e) => e.id == id);
  }
}

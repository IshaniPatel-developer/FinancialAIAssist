import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/local_expense_datasource.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final LocalExpenseDataSource dataSource;

  ExpenseRepositoryImpl(this.dataSource);

  @override
  Future<List<Expense>> getAllExpenses() => dataSource.getAllExpenses();

  @override
  Future<void> addExpense(Expense expense) => dataSource.addExpense(expense);

  @override
  Future<void> deleteExpense(String id) => dataSource.deleteExpense(id);

  @override
  Future<Map<String, double>> getCategoryTotals() async {
    final expenses = await dataSource.getAllExpenses();
    final Map<String, double> totals = {};
    for (final e in expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return totals;
  }

  @override
  Future<double> getTotalThisMonth() async {
    final expenses = await dataSource.getAllExpenses();
    final now = DateTime.now();
    final filtered = expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .toList();
    double total = 0.0;
    for (final e in filtered) {
      total += e.amount;
    }
    return total;
  }
}

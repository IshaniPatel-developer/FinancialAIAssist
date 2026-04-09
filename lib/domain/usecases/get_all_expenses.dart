import '../entities/expense.dart';
import '../repositories/expense_repository.dart';

class GetAllExpenses {
  final ExpenseRepository repository;
  GetAllExpenses(this.repository);

  Future<List<Expense>> call() => repository.getAllExpenses();
}

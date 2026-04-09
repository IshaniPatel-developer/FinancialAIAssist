import 'package:get_it/get_it.dart';
import '../../data/datasources/local_expense_datasource.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_expense.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/get_all_expenses.dart';
import '../../presentation/bloc/expense_bloc.dart';

final sl = GetIt.instance;

void initDependencies() {
  // Data sources
  sl.registerLazySingleton<LocalExpenseDataSource>(
    () => LocalExpenseDataSource(),
  );

  // Repositories
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(sl()),
  );

  // Use cases
  sl.registerLazySingleton(() => GetAllExpenses(sl()));
  sl.registerLazySingleton(() => AddExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));

  // BLoC
  sl.registerFactory(
    () => ExpenseBloc(
      getAllExpenses: sl(),
      addExpense: sl(),
      deleteExpense: sl(),
      repository: sl(),
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/usecases/add_expense.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/get_all_expenses.dart';
import 'expense_event.dart';
import 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final GetAllExpenses getAllExpenses;
  final AddExpense addExpense;
  final DeleteExpense deleteExpense;
  final ExpenseRepository repository;
  final _uuid = const Uuid();

  ExpenseBloc({
    required this.getAllExpenses,
    required this.addExpense,
    required this.deleteExpense,
    required this.repository,
  }) : super(const ExpenseState()) {
    on<LoadExpenses>(_onLoad);
    on<AddExpenseEvent>(_onAdd);
    on<DeleteExpenseEvent>(_onDelete);
    on<SendChatMessage>(_onChat);
  }

  Future<void> _onLoad(LoadExpenses event, Emitter<ExpenseState> emit) async {
    emit(state.copyWith(status: ExpenseStatus.loading));
    try {
      final expenses = await getAllExpenses();
      final categoryTotals = await repository.getCategoryTotals();
      final totalThisMonth = await repository.getTotalThisMonth();
      emit(state.copyWith(
        status: ExpenseStatus.loaded,
        expenses: expenses,
        categoryTotals: categoryTotals,
        totalThisMonth: totalThisMonth,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ExpenseStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onAdd(
      AddExpenseEvent event, Emitter<ExpenseState> emit) async {
    final expense = Expense(
      id: _uuid.v4(),
      title: event.title,
      amount: event.amount,
      category: event.category,
      date: event.date,
      note: event.note,
    );
    await addExpense(expense);
    add(const LoadExpenses());
  }

  Future<void> _onDelete(
      DeleteExpenseEvent event, Emitter<ExpenseState> emit) async {
    await deleteExpense(event.id);
    add(const LoadExpenses());
  }

  Future<void> _onChat(
      SendChatMessage event, Emitter<ExpenseState> emit) async {
    final userMsg = ChatMessage(
      text: event.message,
      isUser: true,
      timestamp: DateTime.now(),
    );
    emit(state.copyWith(
      chatMessages: [...state.chatMessages, userMsg],
      isChatLoading: true,
    ));

    await Future.delayed(const Duration(milliseconds: 800));

    final response = _generateAIResponse(event.message, state);
    final aiMsg = ChatMessage(
      text: response,
      isUser: false,
      timestamp: DateTime.now(),
    );

    emit(state.copyWith(
      chatMessages: [...state.chatMessages, aiMsg],
      isChatLoading: false,
    ));
  }

  String _generateAIResponse(String message, ExpenseState state) {
    final query = message.toLowerCase();
    final total = state.totalThisMonth;
    final expenses = state.expenses;
    final categoryTotals = state.categoryTotals;

    if (expenses.isEmpty) {
      return "You haven't added any expenses yet! Start by adding your first expense using the ➕ button.";
    }

    // Highest spend category
    if (query.contains('highest') ||
        query.contains('most') ||
        query.contains('top')) {
      if (categoryTotals.isNotEmpty) {
        final topCat = categoryTotals.entries
            .reduce((a, b) => a.value > b.value ? a : b);
        return "Your highest spend is in **${topCat.key}** at ₹${topCat.value.toStringAsFixed(0)}. "
            "Consider reviewing these expenses — small cuts here can save you significantly!";
      }
    }

    // Total spending
    if (query.contains('total') ||
        query.contains('spent') ||
        query.contains('spend') ||
        query.contains('month')) {
      return "You've spent **₹${total.toStringAsFixed(0)}** this month. "
          "${total > 10000 ? "That's looking a bit high — try to identify non-essential expenses." : "Good control! Keep it up."}";
    }

    // Save money tips
    if (query.contains('save') || query.contains('saving') || query.contains('tip')) {
      final foodTotal = categoryTotals['Food'] ?? 0;
      if (foodTotal > 2000) {
        return "💡 Tip: You're spending ₹${foodTotal.toStringAsFixed(0)} on food. "
            "Cooking at home 3x a week could save you ~30%. Meal prep is your best friend!";
      }
      return "💡 Tip: Review subscriptions & entertainment expenses — these are often silent budget killers. "
          "Cancel what you haven't used in 30 days.";
    }

    // Food category
    if (query.contains('food') || query.contains('eat') || query.contains('restaurant')) {
      final foodTotal = categoryTotals['Food'] ?? 0;
      return "🍽️ Food spend this month: **₹${foodTotal.toStringAsFixed(0)}**. "
          "${foodTotal > 3000 ? "That's over ₹3000 — try meal prepping to cut this by 25%!" : "Reasonable! Keep up the good eating habits."}";
    }

    // Transport
    if (query.contains('transport') || query.contains('uber') || query.contains('travel')) {
      final transportTotal = categoryTotals['Transport'] ?? 0;
      return "🚗 Transport spend: **₹${transportTotal.toStringAsFixed(0)}**. "
          "Consider using monthly metro passes or carpooling to reduce this cost.";
    }

    // Recent expenses
    if (query.contains('recent') || query.contains('latest') || query.contains('last')) {
      if (expenses.isNotEmpty) {
        final recent = expenses.first;
        return "📋 Your most recent expense: **${recent.title}** for ₹${recent.amount.toStringAsFixed(0)} "
            "in ${recent.category}.\n\nYou have ${expenses.length} total expenses tracked.";
      }
    }

    // Budget help
    if (query.contains('budget') || query.contains('limit') || query.contains('overspend')) {
      return "📊 Set a monthly budget of 50% needs, 30% wants, 20% savings (50/30/20 rule). "
          "With ₹${total.toStringAsFixed(0)} spent, review if you're on track!";
    }

    // Hello / greet
    if (query.contains('hi') || query.contains('hello') || query.contains('hey')) {
      return "👋 Hi! I'm your smart financial assistant. You've spent ₹${total.toStringAsFixed(0)} this month. "
          "Ask me for insights, tips, or category breakdowns!";
    }

    // Default
    return "I analyzed your ₹${total.toStringAsFixed(0)} in expenses this month. "
        "Your top category is **${_getTopCategory(categoryTotals)}**. "
        "Want specific tips on saving money or category breakdowns? Just ask! 💬";
  }

  String _getTopCategory(Map<String, double> totals) {
    if (totals.isEmpty) return 'N/A';
    return totals.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
}

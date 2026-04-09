import 'package:equatable/equatable.dart';
import '../../domain/entities/expense.dart';

enum ExpenseStatus { initial, loading, loaded, error }

class ChatMessage extends Equatable {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [text, isUser, timestamp];
}

class ExpenseState extends Equatable {
  final ExpenseStatus status;
  final List<Expense> expenses;
  final Map<String, double> categoryTotals;
  final double totalThisMonth;
  final String? errorMessage;
  final List<ChatMessage> chatMessages;
  final bool isChatLoading;

  const ExpenseState({
    this.status = ExpenseStatus.initial,
    this.expenses = const [],
    this.categoryTotals = const {},
    this.totalThisMonth = 0,
    this.errorMessage,
    this.chatMessages = const [],
    this.isChatLoading = false,
  });

  ExpenseState copyWith({
    ExpenseStatus? status,
    List<Expense>? expenses,
    Map<String, double>? categoryTotals,
    double? totalThisMonth,
    String? errorMessage,
    List<ChatMessage>? chatMessages,
    bool? isChatLoading,
  }) {
    return ExpenseState(
      status: status ?? this.status,
      expenses: expenses ?? this.expenses,
      categoryTotals: categoryTotals ?? this.categoryTotals,
      totalThisMonth: totalThisMonth ?? this.totalThisMonth,
      errorMessage: errorMessage ?? this.errorMessage,
      chatMessages: chatMessages ?? this.chatMessages,
      isChatLoading: isChatLoading ?? this.isChatLoading,
    );
  }

  @override
  List<Object?> get props => [
        status,
        expenses,
        categoryTotals,
        totalThisMonth,
        errorMessage,
        chatMessages,
        isChatLoading,
      ];
}

import 'package:equatable/equatable.dart';

abstract class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

class LoadExpenses extends ExpenseEvent {
  const LoadExpenses();
}

class AddExpenseEvent extends ExpenseEvent {
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String? note;

  const AddExpenseEvent({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  @override
  List<Object?> get props => [title, amount, category, date, note];
}

class DeleteExpenseEvent extends ExpenseEvent {
  final String id;
  const DeleteExpenseEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class SendChatMessage extends ExpenseEvent {
  final String message;
  const SendChatMessage(this.message);

  @override
  List<Object?> get props => [message];
}

part of 'get_expenses_bloc.dart';

sealed class GetExpensesEvent extends Equatable {
  const GetExpensesEvent();

  @override
  List<Object> get props => [];
}

class GetExpenses extends GetExpensesEvent {}

class ResetExpenses extends GetExpensesEvent {}

class GetExpensesUpdated extends GetExpensesEvent {
  final List<Expense> expenses;

  const GetExpensesUpdated(this.expenses);

  @override
  List<Object> get props => [expenses];
}

class GetExpensesFailed extends GetExpensesEvent {
  final String message;

  const GetExpensesFailed({
    this.message = 'Failed to load transactions. Please try again.',
  });

  @override
  List<Object> get props => [message];
}

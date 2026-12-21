import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:expense_repository/expense_repository.dart';

part 'get_expenses_event.dart';
part 'get_expenses_state.dart';

class GetExpensesBloc extends Bloc<GetExpensesEvent, GetExpensesState> {
  final ExpenseRepository expenseRepository;
  StreamSubscription<List<Expense>>? _expenseSubscription;

  GetExpensesBloc(this.expenseRepository) : super(GetExpensesInitial()) {
    on<GetExpenses>((event, emit) async {
      emit(GetExpensesLoading());

      await _expenseSubscription?.cancel();

      _expenseSubscription = expenseRepository.getExpenses().listen(
        (expenses) => add(GetExpensesUpdated(expenses)),
        onError: (error) => add(
          GetExpensesFailed(
            message: _mapErrorMessage(error),
          ),
        ),
      );
    });

    on<ResetExpenses>((event, emit) async {
      await _expenseSubscription?.cancel();
      _expenseSubscription = null;
      emit(GetExpensesInitial());
    });

    on<GetExpensesUpdated>((event, emit) {
      emit(GetExpensesSuccess(event.expenses));
    });

    on<GetExpensesFailed>((event, emit) {
      emit(GetExpensesFailure(message: event.message));
    });
  }

  String _mapErrorMessage(Object error) {
    final text = error.toString();
    if (text.contains('permission-denied')) {
      return 'Access denied. Please sign in again to view your transactions.';
    }
    if (text.contains('Authentication required')) {
      return 'Your session expired. Please sign in again.';
    }
    if (text.contains('unavailable') || text.contains('network')) {
      return 'Network error. Please check your connection and retry.';
    }
    return 'Failed to load transactions. Please try again.';
  }

  @override
  Future<void> close() async {
    await _expenseSubscription?.cancel();
    return super.close();
  }
}

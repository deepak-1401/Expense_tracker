import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:expense_repository/expense_repository.dart';

part 'create_expense_event.dart';
part 'create_expense_state.dart';

class CreateExpenseBloc extends Bloc<CreateExpenseEvent, CreateExpenseState> {
  final ExpenseRepository expenseRepository;
  bool _isSubmitting = false;

  CreateExpenseBloc(this.expenseRepository) : super(CreateExpenseInitial()) {
    on<CreateExpense>((event, emit) async {
      if (_isSubmitting) return;
      _isSubmitting = true;
      emit(CreateExpenseLoading());
      try {
        await expenseRepository.createExpense(event.expense);
        emit(const CreateExpenseSuccess(isUpdate: false));
      } catch (e) {
        emit(CreateExpenseFailure(message: _mapError(e)));
      } finally {
        _isSubmitting = false;
      }
    });

    on<UpdateExpense>((event, emit) async {
      if (_isSubmitting) return;
      _isSubmitting = true;
      emit(CreateExpenseLoading());
      try {
        await expenseRepository.updateExpense(event.expense);
        emit(const CreateExpenseSuccess(isUpdate: true));
      } catch (e) {
        emit(CreateExpenseFailure(message: _mapError(e)));
      } finally {
        _isSubmitting = false;
      }
    });
  }

  String _mapError(Object error) {
    final text = error.toString();
    if (text.contains('Authentication required')) {
      return 'Your session expired. Please sign in again.';
    }
    if (text.contains('permission-denied') || text.contains('Unauthorized')) {
      return 'You do not have permission to modify this transaction.';
    }
    if (error is ArgumentError && error.message != null) {
      return error.message.toString();
    }
    return 'Failed to save transaction. Please try again.';
  }
}

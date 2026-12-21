part of 'create_expense_bloc.dart';

sealed class CreateExpenseState extends Equatable {
  const CreateExpenseState();

  @override
  List<Object> get props => [];
}

final class CreateExpenseInitial extends CreateExpenseState {}

final class CreateExpenseFailure extends CreateExpenseState {
  final String message;

  const CreateExpenseFailure({
    this.message = 'Failed to save transaction. Please try again.',
  });

  @override
  List<Object> get props => [message];
}

final class CreateExpenseLoading extends CreateExpenseState {}

final class CreateExpenseSuccess extends CreateExpenseState {
  final bool isUpdate;

  const CreateExpenseSuccess({this.isUpdate = false});

  @override
  List<Object> get props => [isUpdate];
}

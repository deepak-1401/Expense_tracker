import 'package:expense_repository/expense_repository.dart';

/// Immutable financial summary computed using exact integer paise arithmetic
/// so Income, Expense, and Balance never disagree due to floating-point drift.
class FinancialSummary {
  final int totalIncomePaise;
  final int totalExpensePaise;

  const FinancialSummary({
    required this.totalIncomePaise,
    required this.totalExpensePaise,
  });

  int get totalBalancePaise => totalIncomePaise - totalExpensePaise;

  double get totalIncome => totalIncomePaise / 100.0;
  double get totalExpense => totalExpensePaise / 100.0;
  double get totalBalance => totalBalancePaise / 100.0;

  static const FinancialSummary zero = FinancialSummary(
    totalIncomePaise: 0,
    totalExpensePaise: 0,
  );
}

/// Centralized calculation source of truth for Dashboard and Analytics.
/// Always enforces: `Total Balance = Total Income - Total Expenses`.
FinancialSummary calculateFinancialSummary(List<Expense> transactions) {
  int incomePaise = 0;
  int expensePaise = 0;

  for (final tx in transactions) {
    if (tx.isIncome) {
      incomePaise += tx.amountPaise;
    } else {
      expensePaise += tx.amountPaise;
    }
  }

  return FinancialSummary(
    totalIncomePaise: incomePaise,
    totalExpensePaise: expensePaise,
  );
}

double calculateTotalIncome(List<Expense> transactions) =>
    calculateFinancialSummary(transactions).totalIncome;

double calculateTotalExpense(List<Expense> transactions) =>
    calculateFinancialSummary(transactions).totalExpense;

double calculateTotalBalance(List<Expense> transactions) =>
    calculateFinancialSummary(transactions).totalBalance;

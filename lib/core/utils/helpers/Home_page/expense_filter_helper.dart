import 'package:budget_manager/models/expense_filter_model.dart';
import 'package:expense_repository/expense_repository.dart';

List<Expense> filterAndSortExpenses(
  List<Expense> expenses,
  ExpenseFilter? activeFilter,
) {
  List<Expense> filteredExpenses = List.from(expenses);

  if (activeFilter != null && activeFilter.paymentMethods.isNotEmpty) {
    final allowedMethods = activeFilter.paymentMethods
        .map((m) => m.trim().toLowerCase())
        .toSet();
    filteredExpenses = filteredExpenses
        .where((e) => allowedMethods.contains(e.paymentMethod.trim().toLowerCase()))
        .toList();
  }

  if (activeFilter != null &&
      activeFilter.period != null &&
      activeFilter.period!.isNotEmpty) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    filteredExpenses = filteredExpenses.where((expense) {
      // Compare using local calendar date only to avoid IST/UTC boundary drift.
      final expenseDay = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );

      switch (activeFilter.period) {
        case 'Today':
          return expenseDay == today;
        case 'This Week':
          final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
          final endOfWeek = startOfWeek.add(const Duration(days: 7));
          return !expenseDay.isBefore(startOfWeek) &&
              expenseDay.isBefore(endOfWeek);
        case 'This Month':
          return expenseDay.year == today.year &&
              expenseDay.month == today.month;
        case 'This Year':
          return expenseDay.year == today.year;
        default:
          return true;
      }
    }).toList();
  }

  switch (activeFilter?.sortBy) {
    case 'Amount Low → High':
      filteredExpenses.sort((a, b) => a.amountPaise.compareTo(b.amountPaise));
      break;
    case 'Amount High → Low':
      filteredExpenses.sort((a, b) => b.amountPaise.compareTo(a.amountPaise));
      break;
    case 'Oldest First':
      filteredExpenses.sort((a, b) => a.date.compareTo(b.date));
      break;
    default:
      filteredExpenses.sort((a, b) => b.date.compareTo(a.date));
      break;
  }

  return filteredExpenses;
}

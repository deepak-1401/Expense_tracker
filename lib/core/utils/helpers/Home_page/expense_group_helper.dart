import 'package:expense_repository/expense_repository.dart';
import 'package:intl/intl.dart';

Map<String, List<Expense>> groupExpensesByDate(List<Expense> expenses) {
  final Map<String, List<Expense>> groupedExpenses = {};

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  for (final expense in expenses) {
    final expenseDay = DateTime(
      expense.date.year,
      expense.date.month,
      expense.date.day,
    );

    final String dateTitle;
    if (expenseDay == today) {
      dateTitle = 'TODAY';
    } else if (expenseDay == yesterday) {
      dateTitle = 'YESTERDAY';
    } else {
      // Include year so transactions from the same day in different years
      // never merge into a single group header.
      dateTitle = DateFormat('d MMMM yyyy').format(expenseDay).toUpperCase();
    }

    groupedExpenses.putIfAbsent(dateTitle, () => []);
    groupedExpenses[dateTitle]!.add(expense);
  }

  return groupedExpenses;
}

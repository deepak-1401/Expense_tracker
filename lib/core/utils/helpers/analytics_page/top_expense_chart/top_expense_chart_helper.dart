import 'package:expense_repository/expense_repository.dart';

class TopExpenseChartData {
  final String category;
  final double amount;
  final String color;

  TopExpenseChartData({
    required this.category,
    required this.amount,
    required this.color,
  });
}

class TopExpenseChartHelper {
  static List<TopExpenseChartData> getCategoryBreakdown(
    List<Expense> transactions,
  ) {
    final Map<String, ({int amountPaise, String color})> totals = {};

    for (final tx in transactions) {
      final name = tx.category.name;
      final color = tx.category.color;
      final prev = totals[name];
      totals[name] = (
        amountPaise: (prev?.amountPaise ?? 0) + tx.amountPaise,
        color: color,
      );
    }

    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.amountPaise.compareTo(a.value.amountPaise));

    return sorted
        .map(
          (entry) => TopExpenseChartData(
            category: entry.key,
            amount: entry.value.amountPaise / 100.0,
            color: entry.value.color,
          ),
        )
        .toList();
  }

  static List<TopExpenseChartData> getTopFiveExpenses(
    List<Expense> transactions,
  ) {
    return getCategoryBreakdown(transactions).take(5).toList();
  }
}

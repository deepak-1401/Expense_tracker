import 'package:budget_manager/core/utils/helpers/Home_page/expense_calculation_helper.dart';
import 'package:budget_manager/screens/stats/stats.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';

class SummaryCalculationHelper {
  static double totalSpent(List<Expense> transactions) {
    return calculateFinancialSummary(transactions).totalExpense;
  }

  static double totalIncome(List<Expense> transactions) {
    return calculateFinancialSummary(transactions).totalIncome;
  }

  static double netBalance(List<Expense> transactions) {
    return calculateFinancialSummary(transactions).totalBalance;
  }

  static double highestExpense(List<Expense> transactions) {
    final expensesOnly = transactions.where((t) => t.isExpense).toList();
    if (expensesOnly.isEmpty) return 0;

    return expensesOnly
        .map((e) => e.amount)
        .reduce((a, b) => a > b ? a : b);
  }

  static MapEntry<String, double>? topCategory(List<Expense> transactions) {
    final Map<String, int> categoryTotalsPaise = {};

    for (final tx in transactions.where((t) => t.isExpense)) {
      final categoryName = tx.category.name;
      categoryTotalsPaise[categoryName] =
          (categoryTotalsPaise[categoryName] ?? 0) + tx.amountPaise;
    }

    if (categoryTotalsPaise.isEmpty) return null;

    final top = categoryTotalsPaise.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    return MapEntry(top.key, top.value / 100.0);
  }

  static int averageDivider(
    AnalyticsPeriod period, {
    DateTimeRange? customRange,
  }) {
    final now = DateTime.now();

    switch (period) {
      case AnalyticsPeriod.today:
        return 24;
      case AnalyticsPeriod.week:
        return 7;
      case AnalyticsPeriod.month:
        return DateTime(now.year, now.month + 1, 0).day;
      case AnalyticsPeriod.year:
        return 12;
      case AnalyticsPeriod.custom:
        if (customRange == null) return 1;
        final days = customRange.end
                .difference(DateTime(
                  customRange.start.year,
                  customRange.start.month,
                  customRange.start.day,
                ))
                .inDays +
            1;
        return days > 0 ? days : 1;
    }
  }

  static String averageTitle(AnalyticsPeriod period) {
    switch (period) {
      case AnalyticsPeriod.today:
        return 'Avg / Hour';
      case AnalyticsPeriod.week:
      case AnalyticsPeriod.month:
      case AnalyticsPeriod.custom:
        return 'Avg / Day';
      case AnalyticsPeriod.year:
        return 'Avg / Month';
    }
  }
}

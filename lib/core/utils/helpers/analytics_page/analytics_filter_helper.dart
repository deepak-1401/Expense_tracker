import 'package:budget_manager/screens/stats/stats.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';

/// Filters transactions strictly using local calendar dates (year, month, day)
/// so timezone offsets such as IST (+05:30) never drop boundary-day records.
List<Expense> applyAnalyticsFilter(
  List<Expense> transactions,
  AnalyticsPeriod selectedPeriod, {
  DateTimeRange? customRange,
  DateTime? referenceDate,
}) {
  final now = referenceDate ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  return transactions.where((tx) {
    final txDay = DateTime(tx.date.year, tx.date.month, tx.date.day);

    switch (selectedPeriod) {
      case AnalyticsPeriod.today:
        return txDay == today;
      case AnalyticsPeriod.week:
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 7));
        return !txDay.isBefore(startOfWeek) && txDay.isBefore(endOfWeek);
      case AnalyticsPeriod.month:
        return txDay.year == today.year && txDay.month == today.month;
      case AnalyticsPeriod.year:
        return txDay.year == today.year;
      case AnalyticsPeriod.custom:
        if (customRange == null) return true;
        final startDay = DateTime(
          customRange.start.year,
          customRange.start.month,
          customRange.start.day,
        );
        final endDay = DateTime(
          customRange.end.year,
          customRange.end.month,
          customRange.end.day,
        );
        return !txDay.isBefore(startDay) && !txDay.isAfter(endDay);
    }
  }).toList();
}

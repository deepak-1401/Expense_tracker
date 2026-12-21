import 'package:budget_manager/core/utils/helpers/Home_page/expense_calculation_helper.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/expense_group_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/color_parser_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/expense_validation_helper.dart';
import 'package:budget_manager/core/utils/helpers/analytics_page/analytics_filter_helper.dart';
import 'package:budget_manager/core/utils/helpers/analytics_page/spending_trend/spending_trend_helper.dart';
import 'package:budget_manager/screens/stats/stats.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final food = Category(
    categoryId: 'c_food',
    name: 'Food',
    todayExpense: 0,
    icon: 'food',
    color: '#FFFF9A3D',
    type: 'Expense',
  );

  final salary = Category(
    categoryId: 'c_salary',
    name: 'Salary',
    todayExpense: 0,
    icon: 'income',
    color: '#FF10B981',
    type: 'Income',
  );

  group('Financial calculations', () {
    test('Total Balance equals Total Income minus Total Expenses in paise', () {
      final txs = [
        Expense(
          expenseId: '1',
          category: salary,
          date: DateTime(2026, 6, 1),
          amount: 50000.10,
          type: TransactionTypes.income,
          paymentMethod: 'Bank Transfer',
        ),
        Expense(
          expenseId: '2',
          category: food,
          date: DateTime(2026, 6, 2),
          amount: 150.20,
          type: TransactionTypes.expense,
          paymentMethod: 'Cash',
        ),
        Expense(
          expenseId: '3',
          category: food,
          date: DateTime(2026, 6, 3),
          amount: 19.99,
          type: TransactionTypes.expense,
          paymentMethod: 'UPI',
        ),
      ];

      final summary = calculateFinancialSummary(txs);
      expect(summary.totalIncomePaise, 5000010);
      expect(summary.totalExpensePaise, 17019);
      expect(summary.totalBalancePaise, 4982991);
      expect(summary.totalBalance, 49829.91);
    });
  });

  group('ExpenseValidationHelper', () {
    test('rejects invalid inputs and accepts valid inputs', () {
      expect(
        ExpenseValidationHelper.validate(
          amountText: '',
          selectedCategory: food,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '-50',
          selectedCategory: food,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '0',
          selectedCategory: food,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '12.345',
          selectedCategory: food,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '9999999999',
          selectedCategory: food,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '150',
          selectedCategory: null,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '150',
          selectedCategory: food,
          paymentMethod: '',
          selectedDate: DateTime(2026, 6, 24),
        ),
        isNotNull,
      );
      expect(
        ExpenseValidationHelper.validate(
          amountText: '150.50',
          selectedCategory: food,
          paymentMethod: 'Cash',
          selectedDate: DateTime(2026, 6, 24),
          description: 'Lunch',
        ),
        isNull,
      );
    });
  });

  group('Date boundary, grouping, tooltip, and color helpers', () {
    test('applyAnalyticsFilter handles custom range inclusively on local days',
        () {
      final txs = [
        Expense(
          expenseId: 'before',
          category: food,
          date: DateTime(2026, 6, 23, 23, 59),
          amount: 100,
          paymentMethod: 'Cash',
        ),
        Expense(
          expenseId: 'start',
          category: food,
          date: DateTime(2026, 6, 24, 0, 1),
          amount: 150,
          paymentMethod: 'Cash',
        ),
        Expense(
          expenseId: 'end',
          category: food,
          date: DateTime(2026, 6, 26, 23, 59),
          amount: 200,
          paymentMethod: 'UPI',
        ),
        Expense(
          expenseId: 'after',
          category: food,
          date: DateTime(2026, 6, 27, 0, 1),
          amount: 250,
          paymentMethod: 'Cash',
        ),
      ];

      final filtered = applyAnalyticsFilter(
        txs,
        AnalyticsPeriod.custom,
        customRange: DateTimeRange(
          start: DateTime(2026, 6, 24),
          end: DateTime(2026, 6, 26),
        ),
      );

      expect(filtered.map((e) => e.expenseId).toList(), ['start', 'end']);
    });

    test('groupExpensesByDate includes year to separate cross-year dates', () {
      final txs = [
        Expense(
          expenseId: 'y2025',
          category: food,
          date: DateTime(2025, 6, 24),
          amount: 100,
          paymentMethod: 'Cash',
        ),
        Expense(
          expenseId: 'y2026',
          category: food,
          date: DateTime(2026, 6, 24),
          amount: 150,
          paymentMethod: 'Cash',
        ),
      ];

      final grouped = groupExpensesByDate(txs);
      expect(grouped.keys.length, 2);
      expect(grouped.containsKey('24 JUNE 2025'), isTrue);
      expect(grouped.containsKey('24 JUNE 2026'), isTrue);
    });

    test('SpendingTrendHelper labels PM hours properly', () {
      expect(SpendingTrendHelper.getTooltipLabel(0, AnalyticsPeriod.today), '12AM');
      expect(SpendingTrendHelper.getTooltipLabel(12, AnalyticsPeriod.today), '12PM');
      expect(SpendingTrendHelper.getTooltipLabel(15, AnalyticsPeriod.today), '3PM');
      expect(SpendingTrendHelper.getTooltipLabel(21, AnalyticsPeriod.today), '9PM');
    });

    test('ColorParserHelper parses both 6-digit and 8-digit hex strings', () {
      expect(ColorParserHelper.colorFromString('#FF9A3D'), const Color(0xFFFF9A3D));
      expect(ColorParserHelper.colorFromString('#FFFF9A3D'), const Color(0xFFFF9A3D));
      expect(ColorParserHelper.colorFromString('invalid'), const Color(0xFF6366F1));
    });
  });
}

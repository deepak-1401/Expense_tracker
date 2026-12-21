import 'package:budget_manager/blocs/currency_bloc/currency_bloc.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/expense_calculation_helper.dart';
import 'package:budget_manager/core/utils/helpers/analytics_page/summary_card/summary_calculation_helper.dart';
import 'package:budget_manager/core/utils/helpers/analytics_page/summary_card/summary_period_helper.dart';
import 'package:budget_manager/core/utils/helpers/shared/currency_formatter.dart';
import 'package:budget_manager/screens/stats/stats.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SummaryCardLayout extends StatelessWidget {
  final List<Expense> expenses;
  final AnalyticsPeriod selectedPeriod;
  final DateTimeRange? customRange;

  const SummaryCardLayout({
    super.key,
    required this.expenses,
    required this.selectedPeriod,
    this.customRange,
  });

  Widget _summaryCard({
    required BuildContext context,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String value,
    String? subtitle,
  }) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: extraColors.container,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: extraColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 22),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: extraColors.fadeText, fontSize: 12),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  color: extraColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: extraColors.fadeText, fontSize: 11),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;
    final currencyState = context.watch<CurrencyBloc>().state;

    final summary = calculateFinancialSummary(expenses);
    final highestExpense = SummaryCalculationHelper.highestExpense(expenses);
    final topCategoryEntry = SummaryCalculationHelper.topCategory(expenses);
    final topCategoryName = topCategoryEntry?.key ?? '--';
    final topCategoryAmount = topCategoryEntry?.value ?? 0.0;
    final averageAmount = summary.totalExpense /
        SummaryCalculationHelper.averageDivider(
          selectedPeriod,
          customRange: customRange,
        );
    final averageTitle = SummaryCalculationHelper.averageTitle(selectedPeriod);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                SummaryPeriodHelper.getTitle(selectedPeriod),
                style: TextStyle(
                  color: extraColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                SummaryPeriodHelper.getSubtitle(
                  selectedPeriod,
                  customRange: customRange,
                ),
                style: TextStyle(color: extraColors.fadeText, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            children: [
              _summaryCard(
                context: context,
                icon: Icons.arrow_downward_rounded,
                accentColor: extraColors.success,
                title: 'Total Income',
                value: CurrencyFormatter.format(
                  amount: summary.totalIncome,
                  symbol: currencyState.symbol,
                  decimalDigits: 2,
                ),
              ),
              _summaryCard(
                context: context,
                icon: Icons.arrow_upward_rounded,
                accentColor: extraColors.error,
                title: 'Total Expenses',
                value: CurrencyFormatter.format(
                  amount: summary.totalExpense,
                  symbol: currencyState.symbol,
                  decimalDigits: 2,
                ),
              ),
              _summaryCard(
                context: context,
                icon: Icons.account_balance_wallet_outlined,
                accentColor: colorScheme.primary,
                title: 'Net Balance',
                value: CurrencyFormatter.format(
                  amount: summary.totalBalance,
                  symbol: currencyState.symbol,
                  decimalDigits: 2,
                ),
              ),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            children: [
              _summaryCard(
                context: context,
                icon: Icons.local_fire_department_outlined,
                accentColor: extraColors.warning,
                title: 'Highest Expense',
                value: CurrencyFormatter.format(
                  amount: highestExpense,
                  symbol: currencyState.symbol,
                ),
              ),
              _summaryCard(
                context: context,
                icon: Icons.emoji_events_outlined,
                accentColor: colorScheme.secondary,
                title: 'Top Category',
                value: topCategoryName,
                subtitle: CurrencyFormatter.format(
                  amount: topCategoryAmount,
                  symbol: currencyState.symbol,
                ),
              ),
              _summaryCard(
                context: context,
                icon: Icons.calendar_today_outlined,
                accentColor: colorScheme.tertiary,
                title: averageTitle,
                value: CurrencyFormatter.format(
                  amount: averageAmount,
                  symbol: currencyState.symbol,
                ),
              ),
            ],
          ),
        ),
        Divider(color: extraColors.border, thickness: 1, height: 36),
      ],
    );
  }
}

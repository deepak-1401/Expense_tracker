import 'package:budget_manager/blocs/get_expenses_bloc/get_expenses_bloc.dart';
import 'package:budget_manager/core/utils/helpers/analytics_page/analytics_filter_helper.dart';
import 'package:budget_manager/screens/stats/category_pie_chart.dart';
import 'package:budget_manager/screens/stats/payment_method_split_chart.dart';
import 'package:budget_manager/screens/stats/spending_trend_chart.dart';
import 'package:budget_manager/screens/stats/summary_card.dart';
import 'package:budget_manager/screens/stats/top_5_expense_chart.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

enum AnalyticsPeriod {
  today,
  week,
  month,
  year,
  custom,
}

enum AnalyticsTypeFilter {
  all,
  expense,
  income,
}

class StatScreen extends StatefulWidget {
  const StatScreen({super.key});

  @override
  State<StatScreen> createState() => _StatScreenState();
}

class _StatScreenState extends State<StatScreen> {
  AnalyticsPeriod _selectedPeriod = AnalyticsPeriod.month;
  AnalyticsTypeFilter _typeFilter = AnalyticsTypeFilter.expense;
  DateTimeRange? _customRange;

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final initial = _customRange ??
        DateTimeRange(
          start: now.subtract(const Duration(days: 30)),
          end: now,
        );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000, 1, 1),
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: initial,
    );

    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _selectedPeriod = AnalyticsPeriod.custom;
      });
    }
  }

  List<Expense> _filterByType(List<Expense> transactions) {
    switch (_typeFilter) {
      case AnalyticsTypeFilter.expense:
        return transactions.where((t) => t.isExpense).toList();
      case AnalyticsTypeFilter.income:
        return transactions.where((t) => t.isIncome).toList();
      case AnalyticsTypeFilter.all:
        return transactions;
    }
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: BlocBuilder<GetExpensesBloc, GetExpensesState>(
        builder: (context, state) {
          if (state is GetExpensesFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 56,
                      color: extraColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: extraColors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<GetExpensesBloc>().add(GetExpenses());
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is! GetExpensesSuccess) {
            return const Center(child: CircularProgressIndicator());
          }

          final periodTransactions = applyAnalyticsFilter(
            state.expenses,
            _selectedPeriod,
            customRange: _customRange,
          );

          final typedTransactions = _filterByType(periodTransactions);

          final typeLabel = switch (_typeFilter) {
            AnalyticsTypeFilter.expense => 'Expense',
            AnalyticsTypeFilter.income => 'Income',
            AnalyticsTypeFilter.all => 'Transaction',
          };

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Analytics',
                          style: TextStyle(
                            color: extraColors.textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_selectedPeriod == AnalyticsPeriod.custom &&
                            _customRange != null)
                          TextButton.icon(
                            onPressed: _pickCustomRange,
                            icon: const Icon(Icons.date_range, size: 16),
                            label: Text(
                              '${DateFormat('dd MMM').format(_customRange!.start)} - ${DateFormat('dd MMM').format(_customRange!.end)}',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Period Selector
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: AnalyticsPeriod.values.map((period) {
                          final isSelected = _selectedPeriod == period;
                          final label = period == AnalyticsPeriod.custom
                              ? 'CUSTOM'
                              : period.name.toUpperCase();

                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: isSelected,
                              selectedColor: colorScheme.primary,
                              backgroundColor: extraColors.container,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? AppTheme.onBrandGradient(context)
                                    : extraColors.fadeText,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                              onSelected: (_) {
                                if (period == AnalyticsPeriod.custom) {
                                  _pickCustomRange();
                                } else {
                                  setState(() => _selectedPeriod = period);
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Income vs Expense vs All Separation Toggle
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: extraColors.container,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: extraColors.border),
                      ),
                      child: Row(
                        children: AnalyticsTypeFilter.values.map((filter) {
                          final isSelected = _typeFilter == filter;
                          final label = switch (filter) {
                            AnalyticsTypeFilter.expense => 'Expenses',
                            AnalyticsTypeFilter.income => 'Income',
                            AnalyticsTypeFilter.all => 'All',
                          };
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _typeFilter = filter),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppTheme.onBrandGradient(context)
                                        : extraColors.fadeText,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Divider(
                      color: extraColors.border,
                      thickness: 1,
                      height: 32,
                    ),

                    // Summary uses ALL transactions in the period so Income,
                    // Expense, and Net Balance are always exact.
                    SummaryCardLayout(
                      expenses: periodTransactions,
                      selectedPeriod: _selectedPeriod,
                      customRange: _customRange,
                    ),

                    // Category-wise Pie Chart
                    CategoryPieChart(
                      transactions: typedTransactions,
                      title: '$typeLabel Category Breakdown',
                    ),

                    // Trend Chart
                    MySpendingChart(
                      expenses: typedTransactions,
                      selectedPeriod: _selectedPeriod,
                    ),

                    // Top 5 Bar Chart
                    Mychart(
                      expenses: typedTransactions,
                    ),

                    // Payment Method Split
                    PaymentMethodSplitChart(
                      expenses: typedTransactions,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

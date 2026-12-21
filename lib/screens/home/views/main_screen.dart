import 'package:budget_manager/blocs/create_expense_bloc/create_expense_bloc.dart';
import 'package:budget_manager/blocs/currency_bloc/currency_bloc.dart';
import 'package:budget_manager/blocs/get_expenses_bloc/get_expenses_bloc.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/expense_calculation_helper.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/expense_filter_helper.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/expense_group_helper.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/greeting_helper.dart';
import 'package:budget_manager/core/utils/helpers/Home_page/home_date_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/category_icon_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/color_parser_helper.dart';
import 'package:budget_manager/core/utils/helpers/shared/currency_formatter.dart';
import 'package:budget_manager/core/widget/user_avatar.dart';
import 'package:budget_manager/core/widget/user_name_text.dart';
import 'package:budget_manager/models/expense_filter_model.dart';
import 'package:budget_manager/screens/add_expense/blocs/create_categoryblocs/create_category_bloc.dart';
import 'package:budget_manager/screens/add_expense/views/add_expense.dart';
import 'package:budget_manager/screens/home/views/expense_filters.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainScreen extends StatefulWidget {
  final List<Expense> expenses;
  final VoidCallback? onQuickAdd;

  const MainScreen(this.expenses, {super.key, this.onQuickAdd});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  ExpenseFilter? _activeFilter;
  bool _hideAmount = false;

  Future<void> _openEditTransaction(Expense transaction) async {
    final expenseRepo = context.read<ExpenseRepository>();
    final categoryBloc = context.read<CreateCategoryBloc>();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => CreateExpenseBloc(expenseRepo),
            ),
            BlocProvider.value(value: categoryBloc),
          ],
          child: AddExpense(
            existingTransaction: transaction,
            onExpenseSaved: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmAndDelete(Expense transaction) async {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: extraColors.alertDialogBG,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Delete ${transaction.type}?',
            style: TextStyle(color: extraColors.textPrimary),
          ),
          content: Text(
            'Are you sure you want to delete "${transaction.category.name}"? This action cannot be undone.',
            style: TextStyle(color: extraColors.fadeText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(
                'Delete',
                style: TextStyle(
                  color: extraColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) return false;

    try {
      await context.read<ExpenseRepository>().deleteExpense(
            transaction.expenseId,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${transaction.type} deleted'),
            backgroundColor: extraColors.success,
          ),
        );
      }
      return true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete transaction. Please try again.'),
            backgroundColor: extraColors.error,
          ),
        );
      }
      return false;
    }
  }

  bool get _hasActiveFilter {
    final f = _activeFilter;
    if (f == null) return false;
    return (f.period != null && f.period!.isNotEmpty) ||
        f.paymentMethods.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;
    final currencyState = context.watch<CurrencyBloc>().state;

    final filteredTransactions = filterAndSortExpenses(
      widget.expenses,
      _activeFilter,
    );

    // Centralized financial calculation: Balance = Income - Expenses
    final summary = calculateFinancialSummary(filteredTransactions);
    final groupedTransactions = groupExpensesByDate(filteredTransactions);

    return RefreshIndicator(
      onRefresh: () async {
        context.read<GetExpensesBloc>().add(GetExpenses());
        await Future.delayed(const Duration(milliseconds: 300));
      },
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              child: Column(
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const UserAvatar(radius: 26),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Welcome back',
                                    style: TextStyle(
                                      color: extraColors.fadeText,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  UserNameText(
                                    style: TextStyle(
                                      color: extraColors.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.onQuickAdd != null &&
                          MediaQuery.of(context).size.width >= 760)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppTheme.brandGradient(context),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: ElevatedButton.icon(
                            onPressed: widget.onQuickAdd,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: AppTheme.onBrandGradient(context),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Transaction'),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Balance Summary Card (Income, Expenses, Total Balance)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandGradient(context),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.3),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  getGreeting(),
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppTheme.onBrandGradient(context),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  getCurrentDate(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.onBrandGradientMuted(context),
                                    letterSpacing: 0.8,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() => _hideAmount = !_hideAmount);
                              },
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    AppTheme.brandPillOverlay(context),
                              ),
                              icon: Icon(
                                _hideAmount
                                    ? CupertinoIcons.eye_slash_fill
                                    : CupertinoIcons.eye_fill,
                                color: AppTheme.onBrandGradient(context),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'TOTAL BALANCE',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.onBrandGradientMuted(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _hideAmount
                                ? CurrencyFormatter.hiddenAmount(
                                    currencyState.symbol,
                                  )
                                : CurrencyFormatter.format(
                                    amount: summary.totalBalance,
                                    symbol: currencyState.symbol,
                                    decimalDigits: 2,
                                  ),
                            style: TextStyle(
                              fontSize: 36,
                              color: AppTheme.onBrandGradient(context),
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: _BalanceMetricPill(
                                icon: Icons.arrow_downward_rounded,
                                iconColor: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? const Color(0xFF6EE7B7)
                                    : extraColors.success,
                                label: 'Income',
                                value: _hideAmount
                                    ? CurrencyFormatter.hiddenAmount(
                                        currencyState.symbol,
                                      )
                                    : CurrencyFormatter.format(
                                        amount: summary.totalIncome,
                                        symbol: currencyState.symbol,
                                        decimalDigits: 2,
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _BalanceMetricPill(
                                icon: Icons.arrow_upward_rounded,
                                iconColor: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? const Color(0xFFFCA5A5)
                                    : extraColors.error,
                                label: 'Expenses',
                                value: _hideAmount
                                    ? CurrencyFormatter.hiddenAmount(
                                        currencyState.symbol,
                                      )
                                    : CurrencyFormatter.format(
                                        amount: summary.totalExpense,
                                        symbol: currencyState.symbol,
                                        decimalDigits: 2,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Transactions Header & Filter Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Recent Transactions',
                            style: TextStyle(
                              fontSize: 18,
                              color: extraColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${filteredTransactions.length}',
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (_hasActiveFilter)
                            TextButton(
                              onPressed: () {
                                setState(() => _activeFilter = null);
                              },
                              child: Text(
                                'Clear',
                                style: TextStyle(color: extraColors.error),
                              ),
                            ),
                          TextButton.icon(
                            onPressed: () async {
                              final result =
                                  await showModalBottomSheet<ExpenseFilter>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => Filters(
                                  initialFilter: _activeFilter,
                                ),
                              );
                              if (result != null && mounted) {
                                setState(() => _activeFilter = result);
                              }
                            },
                            icon: Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: _hasActiveFilter
                                  ? colorScheme.primary
                                  : extraColors.textPrimary,
                            ),
                            label: Text(
                              _hasActiveFilter &&
                                      (_activeFilter?.period?.isNotEmpty ??
                                          false)
                                  ? _activeFilter!.period!
                                  : 'Filter',
                              style: TextStyle(
                                color: _hasActiveFilter
                                    ? colorScheme.primary
                                    : extraColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Transaction List / Empty State
                  Expanded(
                    child: filteredTransactions.isEmpty
                        ? ListView(
                            children: [
                              const SizedBox(height: 48),
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 68,
                                color: extraColors.fadeIconColor,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _hasActiveFilter
                                    ? 'No matching transactions'
                                    : 'No transactions yet!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: extraColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _hasActiveFilter
                                    ? 'Try clearing or adjusting your filters.'
                                    : 'Tap + to record your first income or expense.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: extraColors.fadeText,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            itemCount: groupedTransactions.length,
                            itemBuilder: (context, i) {
                              final dateTitle =
                                  groupedTransactions.keys.elementAt(i);
                              final items = groupedTransactions[dateTitle]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          dateTitle,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.1,
                                            color: extraColors.fadeText,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Divider(
                                            color: extraColors.border,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ...items.map((tx) {
                                    final isIncome = tx.isIncome;
                                    final amountColor = isIncome
                                        ? extraColors.success
                                        : extraColors.error;
                                    final sign = isIncome ? '+' : '-';

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Dismissible(
                                        key: ValueKey(tx.expenseId),
                                        direction: DismissDirection.endToStart,
                                        confirmDismiss: (_) =>
                                            _confirmAndDelete(tx),
                                        background: Container(
                                          alignment: Alignment.centerRight,
                                          padding:
                                              const EdgeInsets.only(right: 24),
                                          decoration: BoxDecoration(
                                            color: extraColors.error,
                                            borderRadius:
                                                BorderRadius.circular(18),
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.white,
                                          ),
                                        ),
                                        child: Material(
                                          color: extraColors.container,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(18),
                                            onTap: () =>
                                                _openEditTransaction(tx),
                                            child: Container(
                                              padding: const EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                                border: Border.all(
                                                  color: extraColors.border,
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 24,
                                                    backgroundColor:
                                                        ColorParserHelper
                                                            .colorFromString(
                                                      tx.category.color,
                                                    ),
                                                    child: Icon(
                                                      CategoryIconHelper
                                                          .iconFromName(
                                                        tx.category.icon,
                                                      ),
                                                      color: Colors.white,
                                                      size: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          tx.category.name,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            color: extraColors
                                                                .textPrimary,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                        if (tx.description
                                                            .trim()
                                                            .isNotEmpty) ...[
                                                          const SizedBox(
                                                            height: 2,
                                                          ),
                                                          Text(
                                                            tx.description,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              fontSize: 13,
                                                              color: extraColors
                                                                  .fadeText,
                                                            ),
                                                          ),
                                                        ],
                                                        const SizedBox(
                                                          height: 2,
                                                        ),
                                                        Text(
                                                          '${tx.type} • ${tx.paymentMethod}',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            color: extraColors
                                                                .fadeText,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.end,
                                                    children: [
                                                      Text(
                                                        _hideAmount
                                                            ? CurrencyFormatter
                                                                .hiddenAmount(
                                                                currencyState
                                                                    .symbol,
                                                              )
                                                            : '$sign${CurrencyFormatter.format(amount: tx.amount, symbol: currencyState.symbol, decimalDigits: 2)}',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          color: amountColor,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          InkWell(
                                                            onTap: () =>
                                                                _openEditTransaction(
                                                              tx,
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(4),
                                                              child: Icon(
                                                                Icons
                                                                    .edit_outlined,
                                                                size: 16,
                                                                color: extraColors
                                                                    .fadeIconColor,
                                                              ),
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () =>
                                                                _confirmAndDelete(
                                                              tx,
                                                            ),
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .all(4),
                                                              child: Icon(
                                                                Icons
                                                                    .delete_outline,
                                                                size: 16,
                                                                color: extraColors
                                                                    .error,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceMetricPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _BalanceMetricPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final onCard = AppTheme.onBrandGradient(context);
    final onCardMuted = AppTheme.onBrandGradientMuted(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.brandPillOverlay(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.brandPillOverlay(context),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: onCardMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: onCard,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

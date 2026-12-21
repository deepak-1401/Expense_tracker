import 'package:budget_manager/models/expense_filter_model.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:flutter/material.dart';

class Filters extends StatefulWidget {
  final ExpenseFilter? initialFilter;

  const Filters({super.key, this.initialFilter});

  @override
  State<Filters> createState() => _FiltersState();
}

class _FiltersState extends State<Filters> {
  late String _selectedPeriod;
  late String _selectedSort;
  late List<String> _selectedPayments;

  static const _periods = ['Today', 'This Week', 'This Month', 'This Year'];
  static const _payments = ['Cash', 'Credit Card', 'Debit Card', 'UPI', 'Bank Transfer', 'Other'];
  static const _sortOptions = [
    'Newest First',
    'Oldest First',
    'Amount High → Low',
    'Amount Low → High',
  ];

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialFilter?.period ?? '';
    _selectedSort = widget.initialFilter?.sortBy ?? 'Newest First';
    _selectedPayments = List<String>.from(
      widget.initialFilter?.paymentMethods ?? const [],
    );
  }

  void _togglePayment(String payment) {
    setState(() {
      if (_selectedPayments.contains(payment)) {
        _selectedPayments.remove(payment);
      } else {
        _selectedPayments.add(payment);
      }
    });
  }

  void _clearAllFilters() {
    setState(() {
      _selectedPeriod = '';
      _selectedPayments.clear();
      _selectedSort = 'Newest First';
    });
  }

  void _applyFilters() {
    Navigator.pop(
      context,
      ExpenseFilter(
        period: _selectedPeriod,
        paymentMethods: List<String>.from(_selectedPayments),
        sortBy: _selectedSort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: extraColors.container,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: extraColors.fadeText.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Filters',
                style: TextStyle(
                  color: extraColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Period',
              style: TextStyle(
                color: extraColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _periods.map((period) {
                final selected = _selectedPeriod == period;
                return FilterChip(
                  backgroundColor: extraColors.filledColor,
                  selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                  checkmarkColor: colorScheme.primary,
                  label: Text(
                    period,
                    style: TextStyle(
                      color: selected
                          ? extraColors.purpleText
                          : extraColors.textPrimary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedPeriod = selected ? '' : period;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'Payment Method',
              style: TextStyle(
                color: extraColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _payments.map((method) {
                final selected = _selectedPayments.contains(method);
                return FilterChip(
                  backgroundColor: extraColors.filledColor,
                  selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                  checkmarkColor: colorScheme.primary,
                  label: Text(
                    method,
                    style: TextStyle(
                      color: selected
                          ? extraColors.purpleText
                          : extraColors.textPrimary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: selected,
                  onSelected: (_) => _togglePayment(method),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'Sort By',
              style: TextStyle(
                color: extraColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sortOptions.map((option) {
                final selected = _selectedSort == option;
                return FilterChip(
                  backgroundColor: extraColors.filledColor,
                  selectedColor: colorScheme.primary.withValues(alpha: 0.2),
                  checkmarkColor: colorScheme.primary,
                  label: Text(
                    option,
                    style: TextStyle(
                      color: selected
                          ? extraColors.purpleText
                          : extraColors.textPrimary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: selected,
                  onSelected: (_) {
                    setState(() {
                      _selectedSort = option;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clearAllFilters,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: extraColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Clear All',
                      style: TextStyle(color: extraColors.textPrimary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppTheme.brandGradient(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ElevatedButton(
                      onPressed: _applyFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        'Apply Filters',
                        style: TextStyle(
                          color: AppTheme.onBrandGradient(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

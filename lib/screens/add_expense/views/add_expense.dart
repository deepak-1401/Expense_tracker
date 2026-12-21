import 'package:budget_manager/blocs/create_expense_bloc/create_expense_bloc.dart';
import 'package:budget_manager/blocs/currency_bloc/currency_bloc.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/add_expense_date_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/category_icon_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/color_parser_helper.dart';
import 'package:budget_manager/core/utils/helpers/add_expense_page/expense_validation_helper.dart';
import 'package:budget_manager/screens/add_expense/blocs/create_categoryblocs/create_category_bloc.dart';
import 'package:budget_manager/screens/add_expense/views/newcategory.dart';
import 'package:budget_manager/screens/add_expense/views/payment.dart';
import 'package:budget_manager/theme/app_extra_colors.dart';
import 'package:budget_manager/theme/app_theme.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Unified Create / Edit form for both `Expense` and `Income` transactions.
class AddExpense extends StatefulWidget {
  final VoidCallback? onExpenseSaved;
  final Expense? existingTransaction;

  const AddExpense({
    super.key,
    this.onExpenseSaved,
    this.existingTransaction,
  });

  bool get isEditing => existingTransaction != null;

  @override
  State<AddExpense> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _paymentController = TextEditingController();

  late String _draftTransactionId;
  late String _selectedType;
  late DateTime _selectedDate;
  Category? _selectedCategory;
  String _selectedPaymentMethod = '';
  bool _showCategoryPicker = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    if (existing != null) {
      _draftTransactionId = existing.expenseId;
      _selectedType = TransactionTypes.normalize(existing.type);
      _selectedDate = existing.date;
      _selectedCategory = existing.category;
      _selectedPaymentMethod = existing.paymentMethod;
      _amountController.text = existing.amount == existing.amount.truncateToDouble()
          ? existing.amount.toStringAsFixed(0)
          : existing.amount.toStringAsFixed(2);
      _categoryController.text = existing.category.name;
      _descriptionController.text = existing.description;
      _paymentController.text = existing.paymentMethod;
    } else {
      _draftTransactionId = const Uuid().v4();
      _selectedType = TransactionTypes.expense;
      _selectedDate = DateTime.now();
    }
    _dateController.text = AddExpenseDateHelper.formatSelectedDate(_selectedDate);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CreateCategoryBloc>().add(const LoadCategories());
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _paymentController.dispose();
    super.dispose();
  }

  void _resetForm() {
    setState(() {
      _draftTransactionId = const Uuid().v4();
      _amountController.clear();
      _categoryController.clear();
      _descriptionController.clear();
      _paymentController.clear();
      _selectedCategory = null;
      _selectedPaymentMethod = '';
      _selectedDate = DateTime.now();
      _showCategoryPicker = false;
      _dateController.text =
          AddExpenseDateHelper.formatSelectedDate(_selectedDate);
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000, 1, 1),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        // Preserve current time-of-day if picking today so hourly chart works,
        // otherwise anchor at local noon to eliminate UTC midnight shift.
        final isToday = picked.year == now.year &&
            picked.month == now.month &&
            picked.day == now.day;
        _selectedDate = isToday
            ? DateTime(picked.year, picked.month, picked.day, now.hour, now.minute)
            : DateTime(picked.year, picked.month, picked.day, 12, 0);
        _dateController.text =
            AddExpenseDateHelper.formatSelectedDate(_selectedDate);
      });
    }
  }

  Future<void> _pickPaymentMethod() async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => Payment(initialMethod: _selectedPaymentMethod),
    );
    if (result != null && result.isNotEmpty && mounted) {
      setState(() {
        _selectedPaymentMethod = result;
        _paymentController.text = result;
      });
    }
  }

  void _submit(bool isSaving) {
    if (isSaving) return;

    final error = ExpenseValidationHelper.validate(
      amountText: _amountController.text,
      selectedCategory: _selectedCategory,
      paymentMethod: _selectedPaymentMethod,
      selectedDate: _selectedDate,
      description: _descriptionController.text,
      type: _selectedType,
    );

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final parsedAmount =
        (double.parse(_amountController.text.trim().replaceAll(',', '')) * 100)
                .round() /
            100.0;

    final transaction = Expense(
      expenseId: _draftTransactionId,
      category: _selectedCategory!,
      date: _selectedDate,
      amount: parsedAmount,
      type: _selectedType,
      description: _descriptionController.text.trim(),
      paymentMethod: _selectedPaymentMethod,
      createdAt: widget.existingTransaction?.createdAt ?? DateTime.now(),
    );

    if (widget.isEditing) {
      context.read<CreateExpenseBloc>().add(UpdateExpense(transaction));
    } else {
      context.read<CreateExpenseBloc>().add(CreateExpense(transaction));
    }
  }

  @override
  Widget build(BuildContext context) {
    final extraColors = Theme.of(context).extension<AppExtraColors>()!;
    final colorScheme = Theme.of(context).colorScheme;
    final currencyState = context.watch<CurrencyBloc>().state;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: BlocConsumer<CreateExpenseBloc, CreateExpenseState>(
        listener: (context, state) {
          if (state is CreateExpenseSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.isUpdate
                      ? '$_selectedType updated successfully!'
                      : '$_selectedType saved successfully!',
                ),
                backgroundColor: extraColors.success,
              ),
            );
            if (!widget.isEditing) {
              _resetForm();
            }
            widget.onExpenseSaved?.call();
          } else if (state is CreateExpenseFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: extraColors.error,
              ),
            );
          }
        },
        builder: (context, saveState) {
          final isSaving = saveState is CreateExpenseLoading;

          return Scaffold(
            appBar: widget.isEditing
                ? AppBar(
                    title: Text(
                      'Edit $_selectedType',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                  )
                : null,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!widget.isEditing) ...[
                          Text(
                            'Add Transaction',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              color: extraColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],

                        // Income vs Expense Segmented Toggle
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: extraColors.container,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: extraColors.border),
                          ),
                          child: Row(
                            children: TransactionTypes.all.map((type) {
                              final isSelected = _selectedType == type;
                              final isIncome = type == TransactionTypes.income;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: isSaving
                                      ? null
                                      : () {
                                          setState(() {
                                            if (_selectedType != type) {
                                              _selectedType = type;
                                              _selectedCategory = null;
                                              _categoryController.clear();
                                            }
                                          });
                                        },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: isSelected
                                          ? (isIncome
                                              ? LinearGradient(
                                                  colors: [
                                                    extraColors.success,
                                                    const Color(0xFF0D9488),
                                                  ],
                                                )
                                              : AppTheme.brandGradient(context))
                                          : null,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          isIncome
                                              ? Icons.arrow_downward_rounded
                                              : Icons.arrow_upward_rounded,
                                          size: 18,
                                          color: isSelected
                                              ? (isIncome
                                                  ? Colors.white
                                                  : AppTheme.onBrandGradient(
                                                      context,
                                                    ))
                                              : extraColors.fadeText,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          type,
                                          style: TextStyle(
                                            color: isSelected
                                                ? (isIncome
                                                    ? Colors.white
                                                    : AppTheme.onBrandGradient(
                                                        context,
                                                      ))
                                                : extraColors.fadeText,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Amount Field
                        TextFormField(
                          controller: _amountController,
                          enabled: !isSaving,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: extraColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Amount',
                            filled: true,
                            fillColor: extraColors.container,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 20,
                            ),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(left: 20, right: 8),
                              child: Center(
                                widthFactor: 1,
                                child: Text(
                                  currencyState.symbol,
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                            hintText: '0.00',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: extraColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide(color: extraColors.border),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Category Selector
                        TextFormField(
                          readOnly: true,
                          enabled: !isSaving,
                          controller: _categoryController,
                          onTap: () {
                            setState(() {
                              _showCategoryPicker = !_showCategoryPicker;
                            });
                          },
                          style: TextStyle(color: extraColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Category',
                            hintText: 'Tap to choose category',
                            filled: true,
                            fillColor: extraColors.container,
                            contentPadding: const EdgeInsets.all(18),
                            prefixIcon: _selectedCategory == null
                                ? Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: CircleAvatar(
                                      radius: 16,
                                      backgroundColor: colorScheme.primary,
                                      child: const Icon(
                                        Icons.category_outlined,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: CircleAvatar(
                                      radius: 16,
                                      backgroundColor:
                                          ColorParserHelper.colorFromString(
                                        _selectedCategory!.color,
                                      ),
                                      child: Icon(
                                        CategoryIconHelper.iconFromName(
                                          _selectedCategory!.icon,
                                        ),
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Add custom category',
                                  onPressed: isSaving
                                      ? null
                                      : () async {
                                          await showDialog(
                                            context: context,
                                            builder: (_) => BlocProvider.value(
                                              value: context
                                                  .read<CreateCategoryBloc>(),
                                              child: NewCategory(
                                                type: _selectedType,
                                              ),
                                            ),
                                          );
                                        },
                                  icon: Icon(
                                    Icons.add_circle_outline,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                Icon(
                                  _showCategoryPicker
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: extraColors.fadeText,
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: extraColors.border),
                            ),
                          ),
                        ),

                        if (_showCategoryPicker)
                          BlocBuilder<CreateCategoryBloc, CreateCategoryState>(
                            builder: (context, catState) {
                              if (catState is CreateCategoryLoading) {
                                return const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }

                              if (catState is CreateCategoryFailure) {
                                return Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    catState.message,
                                    style: TextStyle(color: extraColors.error),
                                  ),
                                );
                              }

                              final allCats = catState is CreateCategoryLoadSuccess
                                  ? catState.categories
                                  : DefaultCategories.all;

                              final filteredCats = allCats
                                  .where((c) => c.type == _selectedType)
                                  .toList();

                              if (filteredCats.isEmpty) {
                                return Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    'No categories available. Tap + to add one.',
                                    style: TextStyle(color: extraColors.fadeText),
                                  ),
                                );
                              }

                              return Container(
                                margin: const EdgeInsets.only(top: 8),
                                constraints: const BoxConstraints(maxHeight: 220),
                                decoration: BoxDecoration(
                                  color: extraColors.container,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: extraColors.border),
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  padding: const EdgeInsets.all(8),
                                  itemCount: filteredCats.length,
                                  itemBuilder: (context, i) {
                                    final c = filteredCats[i];
                                    final isSelected =
                                        _selectedCategory?.categoryId ==
                                            c.categoryId;
                                    return Card(
                                      elevation: 0,
                                      color: isSelected
                                          ? colorScheme.primary
                                              .withValues(alpha: 0.14)
                                          : extraColors.filledColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: ListTile(
                                        onTap: () {
                                          setState(() {
                                            _selectedCategory = c;
                                            _categoryController.text = c.name;
                                            _showCategoryPicker = false;
                                          });
                                        },
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              ColorParserHelper.colorFromString(
                                            c.color,
                                          ),
                                          child: Icon(
                                            CategoryIconHelper.iconFromName(
                                              c.icon,
                                            ),
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                        ),
                                        title: Text(
                                          c.name,
                                          style: TextStyle(
                                            color: extraColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        trailing: isSelected
                                            ? Icon(
                                                Icons.check_circle,
                                                color: colorScheme.primary,
                                              )
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 16),

                        // Description / Note Field
                        TextFormField(
                          controller: _descriptionController,
                          enabled: !isSaving,
                          maxLength: ExpenseValidationHelper.maxDescriptionLength,
                          maxLines: 2,
                          minLines: 1,
                          style: TextStyle(color: extraColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Description / Note (optional)',
                            hintText: 'e.g., Lunch with friends',
                            filled: true,
                            fillColor: extraColors.container,
                            contentPadding: const EdgeInsets.all(18),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(10),
                              child: CircleAvatar(
                                radius: 16,
                                backgroundColor: const Color(0xFF6366F1),
                                child: const Icon(
                                  Icons.notes_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: extraColors.border),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Date Field
                        TextFormField(
                          controller: _dateController,
                          enabled: !isSaving,
                          readOnly: true,
                          onTap: _pickDate,
                          style: TextStyle(color: extraColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Date',
                            filled: true,
                            fillColor: extraColors.container,
                            contentPadding: const EdgeInsets.all(18),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(10),
                              child: const CircleAvatar(
                                radius: 16,
                                backgroundColor: Color(0xFF06B6D4),
                                child: Icon(
                                  Icons.calendar_month_outlined,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: extraColors.border),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Payment Method Field
                        TextFormField(
                          controller: _paymentController,
                          enabled: !isSaving,
                          readOnly: true,
                          onTap: _pickPaymentMethod,
                          style: TextStyle(color: extraColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Payment Method',
                            hintText: 'Tap to select payment method',
                            filled: true,
                            fillColor: extraColors.container,
                            contentPadding: const EdgeInsets.all(18),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.all(10),
                              child: const CircleAvatar(
                                radius: 16,
                                backgroundColor: Color(0xFFF59E0B),
                                child: Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                            suffixIcon: Icon(
                              Icons.expand_more,
                              color: extraColors.fadeText,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: extraColors.border),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Save Button (Disabled + Spinner while saving)
                        SizedBox(
                          height: 56,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppTheme.brandGradient(context),
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.primary
                                      .withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                disabledBackgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              onPressed: isSaving ? null : () => _submit(isSaving),
                              child: isSaving
                                  ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: AppTheme.onBrandGradient(context),
                                      ),
                                    )
                                  : Text(
                                      widget.isEditing
                                          ? 'Update $_selectedType'
                                          : 'Save $_selectedType',
                                      style: TextStyle(
                                        color: AppTheme.onBrandGradient(context),
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

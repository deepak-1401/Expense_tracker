import 'package:expense_repository/expense_repository.dart';

class ExpenseValidationHelper {
  static const double maxAllowedAmount = 100000000.0; // ₹10 Cr
  static const int maxDescriptionLength = 500;

  static String? validate({
    required String amountText,
    required Category? selectedCategory,
    required String paymentMethod,
    required DateTime? selectedDate,
    String description = '',
    String type = TransactionTypes.expense,
  }) {
    final trimmedAmount = amountText.trim().replaceAll(',', '');
    if (trimmedAmount.isEmpty) {
      return 'Please enter an amount';
    }

    final amount = double.tryParse(trimmedAmount);
    if (amount == null || !amount.isFinite) {
      return 'Please enter a valid numeric amount';
    }

    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    if (amount > maxAllowedAmount) {
      return 'Amount exceeds maximum allowed limit';
    }

    if (trimmedAmount.contains('.')) {
      final decimals = trimmedAmount.split('.')[1];
      if (decimals.length > 2) {
        return 'Amount can have at most 2 decimal places';
      }
    }

    if (selectedCategory == null || selectedCategory.name.trim().isEmpty) {
      return 'Please select a category';
    }

    if (paymentMethod.trim().isEmpty) {
      return 'Please select a payment method';
    }

    if (selectedDate == null) {
      return 'Please select a valid date';
    }

    final minDate = DateTime(2000, 1, 1);
    final maxDate = DateTime.now().add(const Duration(days: 365));
    if (selectedDate.isBefore(minDate) || selectedDate.isAfter(maxDate)) {
      return 'Please choose a date between 2000 and 1 year from today';
    }

    if (description.trim().length > maxDescriptionLength) {
      return 'Description cannot exceed $maxDescriptionLength characters';
    }

    if (type != TransactionTypes.expense && type != TransactionTypes.income) {
      return 'Invalid transaction type';
    }

    return null;
  }
}

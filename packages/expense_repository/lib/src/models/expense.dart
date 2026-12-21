import 'package:expense_repository/expense_repository.dart';

class TransactionTypes {
  static const String expense = 'Expense';
  static const String income = 'Income';

  static const List<String> all = [expense, income];

  static String normalize(String? raw) {
    if (raw != null && raw.trim().toLowerCase() == 'income') {
      return income;
    }
    return expense;
  }
}

/// Formats a local calendar date as `YYYY-MM-DD` without UTC conversion so
/// timezone offsets (such as IST +05:30) never shift the transaction day.
String formatDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Represents a single personal finance transaction (`Income` or `Expense`).
class Expense {
  String expenseId;
  String userId;
  Category category;
  DateTime date;
  double amount;
  String type; // 'Expense' | 'Income'
  String description;
  String paymentMethod;
  DateTime createdAt;
  DateTime? updatedAt;

  Expense({
    required this.expenseId,
    this.userId = '',
    required this.category,
    required this.date,
    required this.amount,
    this.type = TransactionTypes.expense,
    this.description = '',
    required this.paymentMethod,
    DateTime? createdAt,
    this.updatedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Standardized alias matching the Firestore `transactionId` field.
  String get transactionId => expenseId;

  /// Exact integer minor units (e.g., paise for INR / cents for USD) to avoid
  /// floating-point accumulation drift.
  int get amountPaise => (amount * 100).round();

  bool get isIncome => TransactionTypes.normalize(type) == TransactionTypes.income;
  bool get isExpense => !isIncome;

  String get dateKey => formatDateKey(date);

  static Expense get empty => Expense(
        expenseId: '',
        userId: '',
        category: Category.empty,
        date: DateTime.now(),
        amount: 0,
        type: TransactionTypes.expense,
        description: '',
        paymentMethod: '',
        createdAt: DateTime.now(),
      );

  Expense copyWith({
    String? expenseId,
    String? userId,
    Category? category,
    DateTime? date,
    double? amount,
    String? type,
    String? description,
    String? paymentMethod,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Expense(
      expenseId: expenseId ?? this.expenseId,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      description: description ?? this.description,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  ExpenseEntity toEntity() {
    return ExpenseEntity(
      expenseId: expenseId,
      userId: userId,
      category: category,
      date: date,
      amount: amount,
      type: TransactionTypes.normalize(type),
      description: description,
      paymentMethod: paymentMethod,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static Expense fromEntity(ExpenseEntity entity) {
    return Expense(
      expenseId: entity.expenseId,
      userId: entity.userId,
      category: entity.category,
      date: entity.date,
      amount: entity.amount,
      type: entity.type,
      description: entity.description,
      paymentMethod: entity.paymentMethod,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}

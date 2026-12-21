import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_repository/src/entities/category_entities.dart';
import 'package:expense_repository/src/models/models.dart';

class ExpenseEntity {
  String expenseId;
  String userId;
  Category category;
  DateTime date;
  double amount;
  String type;
  String description;
  String paymentMethod;
  DateTime createdAt;
  DateTime? updatedAt;

  ExpenseEntity({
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

  Map<String, dynamic> toDocument({
    bool useServerCreatedAt = false,
    bool useServerUpdatedAt = false,
  }) {
    final normalizedAmountPaise = (amount * 100).round();
    final normalizedAmount = normalizedAmountPaise / 100.0;

    return {
      'transactionId': expenseId,
      'userId': userId,
      'amount': normalizedAmount,
      'amountPaise': normalizedAmountPaise,
      'type': TransactionTypes.normalize(type),
      'category': category.copyWith(userId: userId).toEntity().toDocument(),
      'description': description.trim(),
      'date': Timestamp.fromDate(date),
      'dateKey': formatDateKey(date),
      'paymentMethod': paymentMethod.trim(),
      'createdAt': useServerCreatedAt
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt),
      if (useServerUpdatedAt)
        'updatedAt': FieldValue.serverTimestamp()
      else if (updatedAt != null)
        'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  static ExpenseEntity fromDocument(Map<String, dynamic> doc) {
    final rawDate = doc['date'];
    final DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate().toLocal();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate.toLocal();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate)?.toLocal() ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final rawCreatedAt = doc['createdAt'];
    final DateTime parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate().toLocal();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt.toLocal();
    } else {
      parsedCreatedAt = parsedDate;
    }

    final rawUpdatedAt = doc['updatedAt'];
    final DateTime? parsedUpdatedAt = rawUpdatedAt is Timestamp
        ? rawUpdatedAt.toDate().toLocal()
        : rawUpdatedAt is DateTime
            ? rawUpdatedAt.toLocal()
            : null;

    final rawAmountPaise = doc['amountPaise'];
    final rawAmount = doc['amount'];
    final double parsedAmount;
    if (rawAmountPaise is num) {
      parsedAmount = rawAmountPaise.round() / 100.0;
    } else if (rawAmount is num) {
      parsedAmount = (rawAmount.toDouble() * 100).round() / 100.0;
    } else {
      parsedAmount = 0.0;
    }

    final rawCategory = doc['category'];
    final Category parsedCategory = rawCategory is Map<String, dynamic>
        ? Category.fromEntity(CategoryEntity.fromDocument(rawCategory))
        : rawCategory is Map
            ? Category.fromEntity(
                CategoryEntity.fromDocument(
                  Map<String, dynamic>.from(rawCategory),
                ),
              )
            : Category.empty;

    return ExpenseEntity(
      expenseId: (doc['transactionId'] ?? doc['ExpenseId'] ?? doc['expenseId'] ?? '').toString(),
      userId: (doc['userId'] ?? '').toString(),
      category: parsedCategory,
      date: parsedDate,
      amount: parsedAmount,
      type: TransactionTypes.normalize(doc['type']?.toString()),
      description: (doc['description'] ?? '').toString(),
      paymentMethod: (doc['paymentMethod'] ?? doc['PaymentMethod'] ?? '').toString(),
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
    );
  }
}

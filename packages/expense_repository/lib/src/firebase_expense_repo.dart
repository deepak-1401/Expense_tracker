import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Multi-user isolated Cloud Firestore implementation of [ExpenseRepository].
///
/// Every read, create, update, and delete is strictly scoped under the
/// currently authenticated user's UID subcollections:
///   - `users/{uid}/transactions/{transactionId}`
///   - `users/{uid}/categories/{categoryId}`
///
/// Any `userId` supplied from UI state is ignored and overwritten with the
/// UID resolved from [FirebaseAuth].
class FirebaseExpenseRepo implements ExpenseRepository {
  FirebaseExpenseRepo({
    FirebaseFirestore? firestore,
    FirebaseAuth? firebaseAuth,
    this._currentUidProvider,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _firebaseAuth;
  final String? Function()? _currentUidProvider;

  /// Resolves the active authenticated UID. Throws [StateError] when signed out.
  String _requireCurrentUid() {
    final uid = _currentUidProvider != null
        ? _currentUidProvider()
        : _firebaseAuth.currentUser?.uid;

    if (uid == null || uid.trim().isEmpty) {
      throw StateError('Authentication required: no signed-in user found.');
    }
    return uid.trim();
  }

  CollectionReference<Map<String, dynamic>> _transactionsCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('transactions');
  }

  CollectionReference<Map<String, dynamic>> _categoriesCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('categories');
  }

  void _validateExpenseForWrite(Expense expense) {
    if (expense.expenseId.trim().isEmpty) {
      throw ArgumentError('Transaction ID cannot be empty.');
    }
    if (!expense.amount.isFinite || expense.amount <= 0) {
      throw ArgumentError('Transaction amount must be greater than zero.');
    }
    if (expense.amount > 100000000) {
      throw ArgumentError('Transaction amount exceeds the maximum allowed limit.');
    }
    if (expense.category.name.trim().isEmpty) {
      throw ArgumentError('Transaction category is required.');
    }
    if (expense.paymentMethod.trim().isEmpty) {
      throw ArgumentError('Payment method is required.');
    }
    if (expense.description.trim().length > 500) {
      throw ArgumentError('Description cannot exceed 500 characters.');
    }
  }

  @override
  Future<void> createCategory(Category category) async {
    try {
      final uid = _requireCurrentUid();
      final name = category.name.trim();
      if (category.categoryId.trim().isEmpty) {
        throw ArgumentError('Category ID cannot be empty.');
      }
      if (name.isEmpty || name.length > 50) {
        throw ArgumentError('Category name must be between 1 and 50 characters.');
      }

      final ownedCategory = category.copyWith(
        userId: uid,
        name: name,
        type: TransactionTypes.normalize(category.type),
      );

      await _categoriesCollection(uid)
          .doc(ownedCategory.categoryId)
          .set(ownedCategory.toEntity().toDocument());
    } catch (e, stackTrace) {
      log('FIREBASE CREATE CATEGORY ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<Category>> getCategory() async {
    try {
      final uid = _requireCurrentUid();
      final snapshot = await _categoriesCollection(uid).get();

      final customCategories = snapshot.docs
          .map((doc) {
            final data = Map<String, dynamic>.from(doc.data());
            data['categoryId'] = doc.id;
            return Category.fromEntity(CategoryEntity.fromDocument(data));
          })
          .where((cat) => cat.userId == uid)
          .toList();

      return customCategories;
    } catch (e, stackTrace) {
      log('FIREBASE GET CATEGORIES ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    try {
      final uid = _requireCurrentUid();
      if (categoryId.trim().isEmpty) {
        throw ArgumentError('Category ID cannot be empty.');
      }
      await _categoriesCollection(uid).doc(categoryId).delete();
    } catch (e, stackTrace) {
      log('FIREBASE DELETE CATEGORY ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> createExpense(Expense expense) async {
    try {
      final uid = _requireCurrentUid();
      _validateExpenseForWrite(expense);

      // Always stamp owner UID from FirebaseAuth — never trust UI-provided userId.
      final ownedExpense = expense.copyWith(
        userId: uid,
        type: TransactionTypes.normalize(expense.type),
        description: expense.description.trim(),
        paymentMethod: expense.paymentMethod.trim(),
        createdAt: expense.createdAt,
      );

      final payload = ownedExpense.toEntity().toDocument(
            useServerCreatedAt: true,
          );

      await _transactionsCollection(uid)
          .doc(ownedExpense.expenseId)
          .set(payload);
    } catch (e, stackTrace) {
      log('FIREBASE CREATE TRANSACTION ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    try {
      final uid = _requireCurrentUid();
      _validateExpenseForWrite(expense);

      final docRef = _transactionsCollection(uid).doc(expense.expenseId);
      final existing = await docRef.get();
      if (!existing.exists) {
        throw StateError('Transaction not found for this account.');
      }
      final existingData = existing.data();
      if (existingData == null || existingData['userId'] != uid) {
        throw StateError('Unauthorized: cannot modify another user\'s transaction.');
      }

      final ownedExpense = expense.copyWith(
        userId: uid,
        type: TransactionTypes.normalize(expense.type),
        description: expense.description.trim(),
        paymentMethod: expense.paymentMethod.trim(),
        updatedAt: DateTime.now(),
      );

      final payload = ownedExpense.toEntity().toDocument(
            useServerUpdatedAt: true,
          );
      // Preserve immutable ownership and creation timestamp fields.
      payload['userId'] = uid;
      payload['transactionId'] = expense.expenseId;
      payload['createdAt'] = existingData['createdAt'];

      await docRef.update(payload);
    } catch (e, stackTrace) {
      log('FIREBASE UPDATE TRANSACTION ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }

  @override
  Stream<List<Expense>> getExpenses() {
    final String uid;
    try {
      uid = _requireCurrentUid();
    } catch (e) {
      return Stream.error(e);
    }

    return _transactionsCollection(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      final results = <Expense>[];
      for (final doc in snapshot.docs) {
        final data = Map<String, dynamic>.from(doc.data());
        // Defensive client-side check in addition to subcollection + where + rules.
        if (data['userId'] != uid) {
          continue;
        }
        data['transactionId'] = doc.id;
        results.add(Expense.fromEntity(ExpenseEntity.fromDocument(data)));
      }
      return results;
    });
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    try {
      final uid = _requireCurrentUid();
      if (expenseId.trim().isEmpty) {
        throw ArgumentError('Transaction ID cannot be empty.');
      }

      final docRef = _transactionsCollection(uid).doc(expenseId);
      final existing = await docRef.get();
      if (!existing.exists) {
        return;
      }
      if (existing.data()?['userId'] != uid) {
        throw StateError('Unauthorized: cannot delete another user\'s transaction.');
      }

      await docRef.delete();
    } catch (e, stackTrace) {
      log('FIREBASE DELETE TRANSACTION ERROR: $e', stackTrace: stackTrace);
      rethrow;
    }
  }
}

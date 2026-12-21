import 'dart:async';

import 'package:budget_manager/blocs/create_expense_bloc/create_expense_bloc.dart';
import 'package:budget_manager/blocs/get_expenses_bloc/get_expenses_bloc.dart';
import 'package:budget_manager/screens/add_expense/blocs/create_categoryblocs/create_category_bloc.dart';
import 'package:expense_repository/expense_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// In-memory multi-user fake repository mirroring the strict `users/{uid}/...`
/// isolation rules enforced by `FirebaseExpenseRepo` and `firestore.rules`.
class FakeMultiUserExpenseRepo implements ExpenseRepository {
  String? currentUid;

  final Map<String, Map<String, Expense>> _transactionsByUid = {};
  final Map<String, Map<String, Category>> _categoriesByUid = {};
  final Map<String, StreamController<List<Expense>>> _controllers = {};

  int createCalls = 0;
  Completer<void>? pendingCreateCompleter;

  String _requireUid() {
    final uid = currentUid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Authentication required: no signed-in user found.');
    }
    return uid;
  }

  StreamController<List<Expense>> _controllerFor(String uid) {
    return _controllers.putIfAbsent(
      uid,
      () => StreamController<List<Expense>>.broadcast(),
    );
  }

  void _emit(String uid) {
    final items = (_transactionsByUid[uid]?.values.toList() ?? [])
      ..sort((a, b) => b.date.compareTo(a.date));
    _controllerFor(uid).add(items);
  }

  @override
  Future<void> createCategory(Category category) async {
    final uid = _requireUid();
    final owned = category.copyWith(userId: uid);
    _categoriesByUid.putIfAbsent(uid, () => {})[owned.categoryId] = owned;
  }

  @override
  Future<List<Category>> getCategory() async {
    final uid = _requireUid();
    return _categoriesByUid[uid]?.values.toList() ?? [];
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final uid = _requireUid();
    _categoriesByUid[uid]?.remove(categoryId);
  }

  @override
  Future<void> createExpense(Expense expense) async {
    final uid = _requireUid();
    createCalls++;
    if (pendingCreateCompleter != null) {
      await pendingCreateCompleter!.future;
    }
    // Never trust UI-provided userId — always stamp authenticated uid.
    final owned = expense.copyWith(userId: uid);
    _transactionsByUid.putIfAbsent(uid, () => {})[owned.expenseId] = owned;
    _emit(uid);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    final uid = _requireUid();
    final existing = _transactionsByUid[uid]?[expense.expenseId];
    if (existing == null || existing.userId != uid) {
      throw StateError('Unauthorized: cannot modify another user\'s transaction.');
    }
    final owned = expense.copyWith(userId: uid, updatedAt: DateTime.now());
    _transactionsByUid[uid]![owned.expenseId] = owned;
    _emit(uid);
  }

  @override
  Stream<List<Expense>> getExpenses() async* {
    final uid = _requireUid();
    final initial = (_transactionsByUid[uid]?.values.toList() ?? [])
      ..sort((a, b) => b.date.compareTo(a.date));
    yield initial;
    yield* _controllerFor(uid).stream;
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    final uid = _requireUid();
    final existing = _transactionsByUid[uid]?[expenseId];
    if (existing == null) return;
    if (existing.userId != uid) {
      throw StateError('Unauthorized: cannot delete another user\'s transaction.');
    }
    _transactionsByUid[uid]?.remove(expenseId);
    _emit(uid);
  }

  Future<void> dispose() async {
    for (final c in _controllers.values) {
      await c.close();
    }
  }
}

void main() {
  final foodCategory = Category(
    categoryId: 'default_food',
    name: 'Food',
    todayExpense: 0,
    icon: 'food',
    color: '#FFFF9A3D',
    type: 'Expense',
  );

  group('Multi-user data isolation (testcase1 vs testcase2)', () {
    late FakeMultiUserExpenseRepo repo;

    setUp(() {
      repo = FakeMultiUserExpenseRepo();
    });

    tearDown(() async {
      await repo.dispose();
    });

    test('Account B cannot see, update, or delete Account A expense', () async {
      // Account A signs in and creates the reported bug expense.
      repo.currentUid = 'uid_testcase1';
      final expenseA = Expense(
        expenseId: 'tx_food_150',
        // Simulate spoofed UID coming from untrusted UI state.
        userId: 'uid_spoofed_other_user',
        category: foodCategory,
        date: DateTime(2026, 6, 24, 12, 0),
        amount: 150.0,
        type: TransactionTypes.expense,
        description: 'Lunch',
        paymentMethod: 'Cash',
      );
      await repo.createExpense(expenseA);

      final accountARecords = await repo.getExpenses().first;
      expect(accountARecords.length, 1);
      expect(accountARecords.first.userId, 'uid_testcase1');
      expect(accountARecords.first.amount, 150.0);
      expect(accountARecords.first.paymentMethod, 'Cash');
      expect(accountARecords.first.dateKey, '2026-06-24');

      // Account B signs in — MUST see zero records from Account A.
      repo.currentUid = 'uid_testcase2';
      final accountBRecords = await repo.getExpenses().first;
      expect(accountBRecords, isEmpty);

      // Account B attempting to update Account A's transaction is rejected.
      await expectLater(
        () => repo.updateExpense(expenseA.copyWith(amount: 9999)),
        throwsA(isA<StateError>()),
      );

      // Account B attempting to delete Account A's transaction has no effect on A.
      await repo.deleteExpense('tx_food_150');

      // Switch back to Account A — original record is untouched.
      repo.currentUid = 'uid_testcase1';
      final stillThere = await repo.getExpenses().first;
      expect(stillThere.length, 1);
      expect(stillThere.first.amount, 150.0);
    });

    test('GetExpensesBloc resets state cleanly on logout / account switch',
        () async {
      repo.currentUid = 'uid_testcase1';
      await repo.createExpense(
        Expense(
          expenseId: 'tx_1',
          category: foodCategory,
          date: DateTime(2026, 6, 24),
          amount: 150,
          paymentMethod: 'Cash',
        ),
      );

      final bloc = GetExpensesBloc(repo);
      bloc.add(GetExpenses());
      await pumpEventQueue();
      expect(bloc.state, isA<GetExpensesSuccess>());
      expect(bloc.state.expenses.length, 1);

      // Logout clears in-memory state immediately.
      bloc.add(ResetExpenses());
      await pumpEventQueue();
      expect(bloc.state, isA<GetExpensesInitial>());
      expect(bloc.state.expenses, isEmpty);

      // Switch to Account B and reload — receives empty list, never A's data.
      repo.currentUid = 'uid_testcase2';
      bloc.add(GetExpenses());
      await pumpEventQueue();
      expect(bloc.state, isA<GetExpensesSuccess>());
      expect(bloc.state.expenses, isEmpty);

      await bloc.close();
    });

    test('CreateExpenseBloc prevents duplicate rapid submissions', () async {
      repo.currentUid = 'uid_testcase1';
      repo.pendingCreateCompleter = Completer<void>();

      final bloc = CreateExpenseBloc(repo);
      final tx = Expense(
        expenseId: 'tx_once',
        category: foodCategory,
        date: DateTime(2026, 6, 24),
        amount: 200,
        paymentMethod: 'UPI',
      );

      bloc.add(CreateExpense(tx));
      bloc.add(CreateExpense(tx));
      await pumpEventQueue();
      expect(repo.createCalls, 1);

      repo.pendingCreateCompleter!.complete();
      await pumpEventQueue();
      expect(bloc.state, isA<CreateExpenseSuccess>());

      await bloc.close();
    });

    test('CreateCategoryBloc exposes all 7 required categories and resets',
        () async {
      repo.currentUid = 'uid_testcase1';
      final bloc = CreateCategoryBloc(repo);
      bloc.add(const LoadCategories());
      await pumpEventQueue();

      expect(bloc.state, isA<CreateCategoryLoadSuccess>());
      final names = (bloc.state as CreateCategoryLoadSuccess)
          .categories
          .where((c) => c.type == 'Expense')
          .map((c) => c.name)
          .toSet();

      expect(
        names,
        containsAll([
          'Food',
          'Shopping',
          'Entertainment',
          'Travel',
          'Home Rent',
          'Recharge',
          'Other',
        ]),
      );

      bloc.add(const ResetCategories());
      await pumpEventQueue();
      expect(bloc.state, isA<CreateCategoryInitial>());

      await bloc.close();
    });
  });

  group('Schema serialization', () {
    test('ExpenseEntity.toDocument writes standardized schema fields', () {
      final entity = ExpenseEntity(
        expenseId: 'tx_schema_1',
        userId: 'uid_abc',
        category: foodCategory,
        date: DateTime(2026, 6, 24, 12, 0),
        amount: 150.25,
        type: TransactionTypes.expense,
        description: 'Masala dosa',
        paymentMethod: 'Cash',
        createdAt: DateTime(2026, 6, 24, 12, 0),
      );

      final doc = entity.toDocument();
      expect(doc['transactionId'], 'tx_schema_1');
      expect(doc['userId'], 'uid_abc');
      expect(doc['amount'], 150.25);
      expect(doc['amountPaise'], 15025);
      expect(doc['type'], 'Expense');
      expect(doc['description'], 'Masala dosa');
      expect(doc['paymentMethod'], 'Cash');
      expect(doc['dateKey'], '2026-06-24');
      expect(doc.containsKey('ExpenseId'), isFalse);
      expect(doc.containsKey('PaymentMethod'), isFalse);

      final roundTrip = ExpenseEntity.fromDocument(doc);
      expect(roundTrip.expenseId, 'tx_schema_1');
      expect(roundTrip.userId, 'uid_abc');
      expect(roundTrip.amount, 150.25);
      expect(roundTrip.description, 'Masala dosa');
    });
  });
}

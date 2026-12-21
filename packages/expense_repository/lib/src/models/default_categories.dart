import 'package:expense_repository/src/models/category.dart';

/// Standard built-in categories available to every user without reading a
/// shared Firestore collection.
class DefaultCategories {
  static final List<Category> expenseCategories = [
    Category(
      categoryId: 'default_food',
      name: 'Food',
      todayExpense: 0,
      icon: 'food',
      color: '#FFFF9A3D',
      type: 'Expense',
    ),
    Category(
      categoryId: 'default_shopping',
      name: 'Shopping',
      todayExpense: 0,
      icon: 'shopping',
      color: '#FF9A5DFF',
      type: 'Expense',
    ),
    Category(
      categoryId: 'default_entertainment',
      name: 'Entertainment',
      todayExpense: 0,
      icon: 'movie',
      color: '#FFFF4B5C',
      type: 'Expense',
    ),
    Category(
      categoryId: 'default_travel',
      name: 'Travel',
      todayExpense: 0,
      icon: 'transport',
      color: '#FF06B6D4',
      type: 'Expense',
    ),
    Category(
      categoryId: 'default_home_rent',
      name: 'Home Rent',
      todayExpense: 0,
      icon: 'rent',
      color: '#FF6366F1',
      type: 'Expense',
    ),
    Category(
      categoryId: 'default_recharge',
      name: 'Recharge',
      todayExpense: 0,
      icon: 'phone',
      color: '#FF10B981',
      type: 'Expense',
    ),
    Category(
      categoryId: 'default_other',
      name: 'Other',
      todayExpense: 0,
      icon: 'other',
      color: '#FF64748B',
      type: 'Expense',
    ),
  ];

  static final List<Category> incomeCategories = [
    Category(
      categoryId: 'default_salary',
      name: 'Salary',
      todayExpense: 0,
      icon: 'income',
      color: '#FF10B981',
      type: 'Income',
    ),
    Category(
      categoryId: 'default_freelance',
      name: 'Freelance',
      todayExpense: 0,
      icon: 'investment',
      color: '#FF3B82F6',
      type: 'Income',
    ),
    Category(
      categoryId: 'default_investment',
      name: 'Investment',
      todayExpense: 0,
      icon: 'investment',
      color: '#FF8B5CF6',
      type: 'Income',
    ),
    Category(
      categoryId: 'default_income_other',
      name: 'Other',
      todayExpense: 0,
      icon: 'other',
      color: '#FF14B8A6',
      type: 'Income',
    ),
  ];

  static List<Category> allForType(String type) =>
      type == 'Income' ? incomeCategories : expenseCategories;

  static List<Category> get all => [
        ...expenseCategories,
        ...incomeCategories,
      ];
}

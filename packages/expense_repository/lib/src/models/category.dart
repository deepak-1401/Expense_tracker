import 'package:expense_repository/src/entities/entities.dart';

class Category {
  String categoryId;
  String userId;
  String name;
  int todayExpense;
  String icon;
  String color;
  String type; // 'Expense' | 'Income'

  Category({
    required this.categoryId,
    this.userId = '',
    required this.name,
    required this.todayExpense,
    required this.icon,
    required this.color,
    this.type = 'Expense',
  });

  static final empty = Category(
    categoryId: '',
    userId: '',
    name: '',
    todayExpense: 0,
    icon: '',
    color: '',
    type: 'Expense',
  );

  Category copyWith({
    String? categoryId,
    String? userId,
    String? name,
    int? todayExpense,
    String? icon,
    String? color,
    String? type,
  }) {
    return Category(
      categoryId: categoryId ?? this.categoryId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      todayExpense: todayExpense ?? this.todayExpense,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
    );
  }

  CategoryEntity toEntity() {
    return CategoryEntity(
      categoryId: categoryId,
      userId: userId,
      name: name,
      todayExpense: todayExpense,
      icon: icon,
      color: color,
      type: type,
    );
  }

  static Category fromEntity(CategoryEntity entity) {
    return Category(
      categoryId: entity.categoryId,
      userId: entity.userId,
      name: entity.name,
      todayExpense: entity.todayExpense,
      icon: entity.icon,
      color: entity.color,
      type: entity.type,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Category &&
        other.categoryId == categoryId &&
        other.userId == userId &&
        other.name == name &&
        other.icon == icon &&
        other.color == color &&
        other.type == type;
  }

  @override
  int get hashCode =>
      Object.hash(categoryId, userId, name, icon, color, type);
}

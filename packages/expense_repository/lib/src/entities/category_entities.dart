class CategoryEntity {
  String categoryId;
  String userId;
  String name;
  int todayExpense;
  String icon;
  String color;
  String type;

  CategoryEntity({
    required this.categoryId,
    this.userId = '',
    required this.name,
    required this.todayExpense,
    required this.icon,
    required this.color,
    this.type = 'Expense',
  });

  Map<String, dynamic> toDocument() {
    return {
      'categoryId': categoryId,
      'userId': userId,
      'name': name.trim(),
      'todayExpense': todayExpense,
      'icon': icon,
      'color': color,
      'type': type,
    };
  }

  static CategoryEntity fromDocument(Map<String, dynamic> doc) {
    return CategoryEntity(
      categoryId: (doc['categoryId'] ?? '').toString(),
      userId: (doc['userId'] ?? '').toString(),
      name: (doc['name'] ?? '').toString(),
      todayExpense: (doc['todayExpense'] as num?)?.toInt() ?? 0,
      icon: (doc['icon'] ?? 'other').toString(),
      color: (doc['color'] ?? '#6366F1').toString(),
      type: doc['type'] == 'Income' ? 'Income' : 'Expense',
    );
  }
}

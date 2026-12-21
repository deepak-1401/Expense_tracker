import 'package:equatable/equatable.dart';

class MyUserEntity extends Equatable {
  final String userId;
  final String email;
  final String name;
  final DateTime? createdAt;

  const MyUserEntity({
    required this.userId,
    required this.email,
    required this.name,
    this.createdAt,
  });

  Map<String, Object?> toDocument() {
    return {
      'userId': userId,
      'email': email,
      'name': name,
      if (createdAt != null) 'createdAt': createdAt,
    };
  }

  static MyUserEntity fromDocument(Map<String, dynamic> doc) {
    final rawCreatedAt = doc['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }
    return MyUserEntity(
      userId: (doc['userId'] ?? '').toString(),
      email: (doc['email'] ?? '').toString(),
      name: (doc['name'] ?? '').toString(),
      createdAt: parsedCreatedAt,
    );
  }

  @override
  List<Object?> get props => [userId, email, name, createdAt];
}

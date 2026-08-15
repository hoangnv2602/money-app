import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  final String id;
  final String bookId;
  final String name;
  final double amount;
  final double spentAmount;
  final int month;
  final int year;
  final String? categoryId;
  final String? categoryName;
  final bool isActive;
  final DateTime createdAt;

  const Budget({
    required this.id,
    required this.bookId,
    required this.name,
    required this.amount,
    required this.spentAmount,
    required this.month,
    required this.year,
    this.categoryId,
    this.categoryName,
    this.isActive = true,
    required this.createdAt,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num).toDouble(),
      month: json['month'] as int,
      year: json['year'] as int,
      categoryId: json['categoryId'] as String?,
      categoryName: json['categoryName'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'name': name,
      'amount': amount,
      'spentAmount': spentAmount,
      'month': month,
      'year': year,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'isActive': isActive,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  double get remainingAmount => amount - spentAmount;

  @override
  List<Object?> get props => [
        id,
        bookId,
        name,
        amount,
        spentAmount,
        month,
        year,
        categoryId,
        categoryName,
        isActive,
        createdAt,
      ];
}
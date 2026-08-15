import 'package:equatable/equatable.dart';

enum TransactionType { income, expense, debt }

extension TransactionTypeExtension on TransactionType {
  int get value {
    switch (this) {
      case TransactionType.income:
        return 1;
      case TransactionType.expense:
        return 2;
      case TransactionType.debt:
        return 3;
    }
  }

  static TransactionType fromValue(int value) {
    switch (value) {
      case 1:
        return TransactionType.income;
      case 2:
        return TransactionType.expense;
      case 3:
        return TransactionType.debt;
      default:
        return TransactionType.expense;
    }
  }

  String get displayName {
    switch (this) {
      case TransactionType.income:
        return 'Thu nhập';
      case TransactionType.expense:
        return 'Chi tiêu';
      case TransactionType.debt:
        return 'Vay/Nợ';
    }
  }
}

class Transaction extends Equatable {
  final String id;
  final String bookId;
  final String? walletId;
  final String? walletName;
  final String categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String description;
  final double amount;
  final TransactionType type;
  final DateTime transactionDate;
  final String? note;
  final String? color;
  final bool isRecurring;
  final DateTime createdAt;

  const Transaction({
    required this.id,
    required this.bookId,
    this.walletId,
    this.walletName,
    required this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.description,
    required this.amount,
    required this.type,
    required this.transactionDate,
    this.note,
    this.color,
    this.isRecurring = false,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      walletId: json['walletId'] as String?,
      walletName: json['walletName'] as String?,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String?,
      categoryIcon: json['categoryIcon'] as String?,
      categoryColor: json['categoryColor'] as String?,
      description: json['description'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionTypeExtension.fromValue(json['transactionType'] as int),
      transactionDate: DateTime.parse(json['transactionDate'] as String),
      note: json['note'] as String?,
      color: json['color'] as String?,
      isRecurring: json['isRecurring'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookId': bookId,
      'walletId': walletId,
      'categoryId': categoryId,
      'description': description,
      'amount': amount,
      'transactionType': type.value,
      'transactionDate': transactionDate.toUtc().toIso8601String(),
      'note': note,
      'color': color,
    };
  }

  @override
  List<Object?> get props => [
        id,
        bookId,
        walletId,
        walletName,
        categoryId,
        categoryName,
        categoryIcon,
        categoryColor,
        description,
        amount,
        type,
        transactionDate,
        note,
        color,
        isRecurring,
        createdAt,
      ];
}
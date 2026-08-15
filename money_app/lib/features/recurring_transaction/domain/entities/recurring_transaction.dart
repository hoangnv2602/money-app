import 'package:equatable/equatable.dart';

enum RecurringFrequency { daily, weekly, monthly, yearly }

class RecurringTransaction extends Equatable {
  final String id;
  final String customerId;
  final String? walletId;
  final String? categoryId;
  final double amount;
  final String description;
  final RecurringFrequency frequency;
  final DateTime nextOccurrence;
  final bool isActive;
  final DateTime createdAt;

  const RecurringTransaction({
    required this.id,
    required this.customerId,
    this.walletId,
    this.categoryId,
    required this.amount,
    required this.description,
    required this.frequency,
    required this.nextOccurrence,
    this.isActive = true,
    required this.createdAt,
  });

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) {
    return RecurringTransaction(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      walletId: json['walletId'] as String?,
      categoryId: json['categoryId'] as String?,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      frequency: RecurringFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => RecurringFrequency.monthly,
      ),
      nextOccurrence: DateTime.parse(json['nextOccurrence'] as String),
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'walletId': walletId,
      'categoryId': categoryId,
      'amount': amount,
      'description': description,
      'frequency': frequency.name,
      'nextOccurrence': nextOccurrence.toUtc().toIso8601String(),
      'isActive': isActive,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  RecurringTransaction copyWith({
    String? id,
    String? customerId,
    String? walletId,
    String? categoryId,
    double? amount,
    String? description,
    RecurringFrequency? frequency,
    DateTime? nextOccurrence,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      nextOccurrence: nextOccurrence ?? this.nextOccurrence,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get frequencyLabel {
    switch (frequency) {
      case RecurringFrequency.daily:
        return 'Daily';
      case RecurringFrequency.weekly:
        return 'Weekly';
      case RecurringFrequency.monthly:
        return 'Monthly';
      case RecurringFrequency.yearly:
        return 'Yearly';
    }
  }

  @override
  List<Object?> get props => [
        id,
        customerId,
        walletId,
        categoryId,
        amount,
        description,
        frequency,
        nextOccurrence,
        isActive,
        createdAt,
      ];
}

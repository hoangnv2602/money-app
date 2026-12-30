import 'package:equatable/equatable.dart';

/// Khớp với RecurrenceFrequency phía API (lưu dạng int).
enum RecurringFrequency { daily, weekly, biWeekly, monthly, quarterly, yearly }

extension RecurringFrequencyExtension on RecurringFrequency {
  int get value => switch (this) {
        RecurringFrequency.daily => 1,
        RecurringFrequency.weekly => 2,
        RecurringFrequency.biWeekly => 3,
        RecurringFrequency.monthly => 4,
        RecurringFrequency.quarterly => 5,
        RecurringFrequency.yearly => 6,
      };

  /// Chu kỳ tính theo tháng thì mốc lặp là ngày trong tháng, không phải số ngày.
  bool get isMonthBased =>
      this == RecurringFrequency.monthly ||
      this == RecurringFrequency.quarterly ||
      this == RecurringFrequency.yearly;

  String get label => switch (this) {
        RecurringFrequency.daily => 'Hàng ngày',
        RecurringFrequency.weekly => 'Hàng tuần',
        RecurringFrequency.biWeekly => 'Hai tuần một lần',
        RecurringFrequency.monthly => 'Hàng tháng',
        RecurringFrequency.quarterly => 'Hàng quý',
        RecurringFrequency.yearly => 'Hàng năm',
      };

  static RecurringFrequency fromValue(int value) => switch (value) {
        1 => RecurringFrequency.daily,
        2 => RecurringFrequency.weekly,
        3 => RecurringFrequency.biWeekly,
        5 => RecurringFrequency.quarterly,
        6 => RecurringFrequency.yearly,
        _ => RecurringFrequency.monthly,
      };
}

class RecurringTransaction extends Equatable {
  final String id;
  final String customerId;
  final String walletId;
  final String? walletName;
  final String walletCurrency;
  final String categoryId;
  final String? categoryName;
  final double amount;
  final String description;

  /// 1=Income, 2=Expense, 3=Debt — khớp với TransactionType của API.
  final int transactionType;

  final RecurringFrequency frequency;

  /// Mốc ngày trong tháng, chỉ có với chu kỳ tháng/quý/năm.
  final int? dayOfMonth;

  final DateTime nextOccurrence;

  /// Lần cuối job sinh giao dịch cho quy tắc này.
  final DateTime? lastRunDate;

  final bool isActive;
  final DateTime createdAt;

  const RecurringTransaction({
    required this.id,
    required this.customerId,
    required this.walletId,
    this.walletName,
    this.walletCurrency = 'VND',
    required this.categoryId,
    this.categoryName,
    required this.amount,
    required this.description,
    this.transactionType = 2,
    required this.frequency,
    this.dayOfMonth,
    required this.nextOccurrence,
    this.lastRunDate,
    this.isActive = true,
    required this.createdAt,
  });

  factory RecurringTransaction.fromJson(Map<String, dynamic> json) {
    return RecurringTransaction(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      walletId: json['walletId'] as String,
      walletName: json['walletName'] as String?,
      walletCurrency: json['walletCurrency'] as String? ?? 'VND',
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String?,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      transactionType: json['transactionType'] as int? ?? 2,
      // API trả 'frequency' dạng số, không phải tên enum.
      frequency: RecurringFrequencyExtension.fromValue(json['frequency'] as int? ?? 4),
      dayOfMonth: json['dayOfMonth'] as int?,
      nextOccurrence: DateTime.parse(json['nextRunDate'] as String),
      lastRunDate: json['lastRunDate'] != null
          ? DateTime.parse(json['lastRunDate'] as String)
          : null,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    // Đúng hình dạng CreateRecurringRuleRequest của API.
    return {
      'walletId': walletId,
      'categoryId': categoryId,
      'amount': amount,
      'description': description,
      'transactionType': transactionType,
      'frequency': frequency.value,
      'dayOfMonth': dayOfMonth,
      'startDate': nextOccurrence.toUtc().toIso8601String(),
    };
  }

  /// Đúng hình dạng [RecurringTransaction.fromJson] đọc vào.
  Map<String, dynamic> toCacheJson() => {
        'id': id,
        'customerId': customerId,
        'walletId': walletId,
        'walletName': walletName,
        'walletCurrency': walletCurrency,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'amount': amount,
        'description': description,
        'transactionType': transactionType,
        'frequency': frequency.value,
        'dayOfMonth': dayOfMonth,
        'nextRunDate': nextOccurrence.toUtc().toIso8601String(),
        'lastRunDate': lastRunDate?.toUtc().toIso8601String(),
        'isActive': isActive,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  RecurringTransaction copyWith({
    String? id,
    String? customerId,
    String? walletId,
    String? categoryId,
    double? amount,
    String? description,
    int? transactionType,
    RecurringFrequency? frequency,
    int? dayOfMonth,
    DateTime? nextOccurrence,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      walletId: walletId ?? this.walletId,
      walletName: walletName,
      walletCurrency: walletCurrency,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      transactionType: transactionType ?? this.transactionType,
      frequency: frequency ?? this.frequency,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      nextOccurrence: nextOccurrence ?? this.nextOccurrence,
      lastRunDate: lastRunDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get frequencyLabel => switch (frequency) {
        RecurringFrequency.daily => 'Hàng ngày',
        RecurringFrequency.weekly => 'Hàng tuần',
        RecurringFrequency.biWeekly => 'Hai tuần một lần',
        RecurringFrequency.monthly => 'Hàng tháng',
        RecurringFrequency.quarterly => 'Hàng quý',
        RecurringFrequency.yearly => 'Hàng năm',
      };

  @override
  List<Object?> get props => [
        id,
        customerId,
        walletId,
        categoryId,
        amount,
        description,
        transactionType,
        frequency,
        dayOfMonth,
        nextOccurrence,
        lastRunDate,
        isActive,
        createdAt,
      ];
}

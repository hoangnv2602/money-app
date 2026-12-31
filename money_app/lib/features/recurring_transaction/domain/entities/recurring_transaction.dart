import 'dart:math';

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

  final DateTime? endDate;

  /// Hoá đơn: server chỉ nhắc, người dùng tự bấm trả. [nextOccurrence] là hạn của kỳ đang chờ.
  final bool isBill;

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
    this.endDate,
    this.isBill = false,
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
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
      isBill: json['isBill'] as bool? ?? false,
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
        'endDate': endDate?.toUtc().toIso8601String(),
        'isBill': isBill,
        'isActive': isActive,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  /// Số ngày từ hôm nay tới hạn, âm là đã quá hạn. Đếm theo lịch chứ không theo giờ.
  int daysUntilDue(DateTime now) {
    final due = nextOccurrence.toLocal();
    return DateTime.utc(due.year, due.month, due.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
  }

  /// Chuyển hoá đơn sang kỳ sau. Phải giống `RecurringRule.CompleteOccurrence` bên api/, để lúc
  /// mất mạng cũng ra đúng ngày.
  RecurringTransaction completeOccurrence(DateTime dueDate) {
    final due = dueDate.toLocal();
    final current = nextOccurrence.toLocal();
    if (!isBill || !isActive || !_sameDay(due, current)) return this;

    final next = _after(current);
    return copyWith(
      lastRunDate: nextOccurrence,
      nextOccurrence: next,
      isActive: endDate == null || !next.isAfter(endDate!),
    );
  }

  /// Đổi ngày trả thì kỳ đang chờ cũng dời theo, trong cùng tháng.
  RecurringTransaction alignedToDayOfMonth() {
    if (!isBill || !frequency.isMonthBased || dayOfMonth == null) return this;
    final due = nextOccurrence.toLocal();
    final lastDay = DateTime(due.year, due.month + 1, 0).day;
    return copyWith(
      nextOccurrence: DateTime(due.year, due.month, min(dayOfMonth!, lastDay), due.hour, due.minute,
          due.second, due.millisecond, due.microsecond),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime _after(DateTime current) {
    DateTime at(int year, int month, int day) => DateTime(
        year, month, day, current.hour, current.minute, current.second, current.millisecond, current.microsecond);

    final months = switch (frequency) {
      RecurringFrequency.monthly => 1,
      RecurringFrequency.quarterly => 3,
      RecurringFrequency.yearly => 12,
      _ => 0,
    };
    if (months == 0) {
      final days = switch (frequency) {
        RecurringFrequency.weekly => 7,
        RecurringFrequency.biWeekly => 14,
        _ => 1,
      };
      return at(current.year, current.month, current.day + days);
    }

    final lastDay = DateTime(current.year, current.month + months + 1, 0).day;
    return at(current.year, current.month + months, min(dayOfMonth ?? current.day, lastDay));
  }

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
    DateTime? lastRunDate,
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
      lastRunDate: lastRunDate ?? this.lastRunDate,
      endDate: endDate,
      isBill: isBill,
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
        endDate,
        isBill,
        isActive,
        createdAt,
      ];
}

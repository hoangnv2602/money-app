import 'package:equatable/equatable.dart';

class Budget extends Equatable {
  final String id;

  /// Null = ngân sách áp dụng cho mọi ví. Ngân sách thuộc về người dùng, không thuộc ví.
  final String? walletId;
  final String? walletName;

  final String name;

  /// Loại tiền của hạn mức; chỉ giao dịch ở ví cùng loại tiền mới được tính vào.
  final String currency;

  final double amount;

  /// Server tính từ giao dịch trong tháng, client không tự cộng.
  final double spentAmount;

  /// Còn lại; âm nghĩa là đã tiêu quá hạn mức.
  final double remainingAmount;

  /// Phần trăm đã dùng, do server tính.
  final double usagePercent;
  final int month;
  final int year;
  final String? categoryId;
  final String? categoryName;
  final bool isActive;
  final DateTime createdAt;

  const Budget({
    required this.id,
    this.walletId,
    this.walletName,
    required this.name,
    this.currency = 'VND',
    required this.amount,
    required this.spentAmount,
    this.remainingAmount = 0,
    this.usagePercent = 0,
    required this.month,
    required this.year,
    this.categoryId,
    this.categoryName,
    this.isActive = true,
    required this.createdAt,
  });

  /// Thay số đã tiêu bằng số tính tại máy; hai số dẫn xuất theo nó cũng tính lại.
  Budget withSpent(double spent) => Budget(
    id: id,
    walletId: walletId,
    walletName: walletName,
    name: name,
    currency: currency,
    amount: amount,
    spentAmount: spent,
    remainingAmount: amount - spent,
    usagePercent: amount <= 0 ? 0 : (spent / amount * 100),
    month: month,
    year: year,
    categoryId: categoryId,
    categoryName: categoryName,
    isActive: isActive,
    createdAt: createdAt,
  );

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      walletId: json['walletId'] as String?,
      walletName: json['walletName'] as String?,
      name: json['name'] as String,
      currency: json['currency'] as String? ?? 'VND',
      amount: (json['amount'] as num).toDouble(),
      spentAmount: (json['spentAmount'] as num?)?.toDouble() ?? 0,
      remainingAmount:
          (json['remainingAmount'] as num?)?.toDouble() ??
          ((json['amount'] as num).toDouble() -
              ((json['spentAmount'] as num?)?.toDouble() ?? 0)),
      usagePercent: (json['usagePercent'] as num?)?.toDouble() ?? 0,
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
      'walletId': walletId,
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

  /// Đã tiêu quá hạn mức chưa.
  bool get isOverspent => spentAmount > amount;

  /// Ngân sách này áp cho ví nào; null = mọi ví.
  String get scopeLabel => walletName ?? 'Mọi ví';

  @override
  List<Object?> get props => [
    id,
    walletId,
    walletName,
    name,
    currency,
    amount,
    spentAmount,
    remainingAmount,
    usagePercent,
    month,
    year,
    categoryId,
    categoryName,
    isActive,
    createdAt,
  ];
}

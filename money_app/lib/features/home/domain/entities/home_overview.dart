import 'package:equatable/equatable.dart';

import '../../../../core/utils/category_look.dart';
import '../../../transaction/domain/entities/transaction.dart';

/// Tổng số dư của một loại tiền. Cố ý không gộp các loại tiền vào một con số —
/// cộng VND với USD là số vô nghĩa.
class CurrencyTotal extends Equatable {
  final String currency;
  final double total;
  final int walletCount;

  const CurrencyTotal({
    required this.currency,
    required this.total,
    required this.walletCount,
  });

  factory CurrencyTotal.fromJson(Map<String, dynamic> json) {
    return CurrencyTotal(
      currency: json['currency'] as String,
      total: (json['total'] as num).toDouble(),
      walletCount: json['walletCount'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [currency, total, walletCount];
}

/// Số tiền đã chi của một danh mục trong tháng.
class CategorySpending extends Equatable {
  final String categoryId;
  final String categoryName;
  final String? icon;
  final String? color;
  final double amount;

  /// Tỷ trọng trên tổng chi của tháng.
  final double percent;

  const CategorySpending({
    required this.categoryId,
    required this.categoryName,
    this.icon,
    this.color,
    required this.amount,
    required this.percent,
  });

  factory CategorySpending.fromJson(Map<String, dynamic> json) {
    final look = CategoryLook.of(json['categoryName'] as String?, json['categoryIcon'] as String?,
        json['categoryColor'] as String?);

    return CategorySpending(
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String? ?? '',
      icon: look.$1,
      color: look.$2,
      amount: (json['amount'] as num).toDouble(),
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [categoryId, categoryName, amount, percent];
}

/// Toàn bộ số liệu màn hình tổng quan cần, ghép từ hai endpoint:
/// `/wallets/summary` (số dư) và `/transactions/overview` (thu chi trong tháng).
class HomeOverview extends Equatable {
  final int month;
  final int year;

  /// Loại tiền của các con số thu/chi (theo ví mặc định).
  final String currency;

  final double totalIncome;
  final double totalExpense;
  final double netAmount;

  /// Tổng chi tháng trước, dùng để so sánh.
  final double previousMonthExpense;

  /// Chi trung bình mỗi ngày tính tới thời điểm hiện tại trong tháng.
  final double averageDailyExpense;

  final List<CategorySpending> topSpending;
  final List<Transaction> recentTransactions;

  /// Số dư tách theo từng loại tiền.
  final List<CurrencyTotal> balances;

  /// Số ví người dùng chủ động loại khỏi tổng (ví tiết kiệm...).
  final int excludedWalletCount;

  const HomeOverview({
    required this.month,
    required this.year,
    required this.currency,
    required this.totalIncome,
    required this.totalExpense,
    required this.netAmount,
    this.previousMonthExpense = 0,
    this.averageDailyExpense = 0,
    this.topSpending = const [],
    this.recentTransactions = const [],
    this.balances = const [],
    this.excludedWalletCount = 0,
  });

  /// Chênh lệch chi tiêu so với tháng trước, theo tỷ lệ phần trăm.
  /// Null khi tháng trước chưa có khoản chi nào để so.
  double? get expenseChangePercent {
    if (previousMonthExpense <= 0) return null;
    return (totalExpense - previousMonthExpense) / previousMonthExpense * 100;
  }

  /// Số dư của loại tiền chính; 0 khi người dùng chưa có ví nào.
  double get primaryBalance => balances
      .where((b) => b.currency == currency)
      .fold<double>(0, (sum, b) => sum + b.total);

  /// Còn loại tiền nào khác ngoài loại tiền chính không — để UI biết có nên hiện thêm dòng.
  List<CurrencyTotal> get otherBalances =>
      balances.where((b) => b.currency != currency).toList();

  @override
  List<Object?> get props => [
        month,
        year,
        currency,
        totalIncome,
        totalExpense,
        netAmount,
        previousMonthExpense,
        averageDailyExpense,
        topSpending,
        recentTransactions,
        balances,
        excludedWalletCount,
      ];
}

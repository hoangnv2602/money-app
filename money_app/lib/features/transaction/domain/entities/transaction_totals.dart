import 'package:equatable/equatable.dart';

/// Tổng thu/chi của một kỳ. Server tính trên toàn bộ giao dịch của kỳ, không phải chỉ
/// trang đang hiển thị — cộng ở client sẽ sai ngay khi danh sách có phân trang.
class TransactionTotals extends Equatable {
  final double income;
  final double expense;
  final String currency;

  /// Tổng số giao dịch trong phạm vi — dùng để biết còn dữ liệu để tải thêm hay không.
  final int count;

  const TransactionTotals({
    this.income = 0,
    this.expense = 0,
    this.currency = 'VND',
    this.count = 0,
  });

  double get net => income - expense;

  @override
  List<Object?> get props => [income, expense, currency, count];
}

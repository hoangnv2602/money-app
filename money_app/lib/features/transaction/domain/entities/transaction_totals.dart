import 'package:equatable/equatable.dart';

/// Tổng thu/chi của một kỳ. Tính trên toàn bộ giao dịch của kỳ, không phải chỉ trang
/// đang hiển thị — cộng ở client sẽ sai ngay khi danh sách có phân trang.
class TransactionTotals extends Equatable {
  final double income;
  final double expense;

  /// Hai vế chuyển ví, **không** nằm trong [income]/[expense].
  ///
  /// Chuyển tiền giữa hai ví của cùng một người không phải thu nhập cũng không phải chi
  /// tiêu. Nhưng sổ giao dịch vẫn hiện những dòng đó, nên phần tóm tắt cần hai số này
  /// để giải thích vì sao danh sách có một khoản cộng tiền mà "tiền vào" lại bằng 0.
  final double transferIn;
  final double transferOut;

  /// Điều chỉnh số dư tăng/giảm, cùng lý do với [transferIn]/[transferOut]: không phải
  /// thu nhập/chi tiêu thật nên đứng ngoài [income]/[expense].
  final double adjustmentIncrease;
  final double adjustmentDecrease;

  /// Khoản người dùng chọn không tính vào báo cáo, cũng đứng ngoài [income]/[expense].
  final double excludedIncome;
  final double excludedExpense;

  /// Loại tiền mà hai tổng trên được tính theo. Giao dịch ở ví khác loại tiền **không**
  /// được cộng vào — app không có tỷ giá.
  final String currency;

  /// Tổng số giao dịch trong phạm vi — dùng để biết còn dữ liệu để tải thêm hay không.
  final int count;

  const TransactionTotals({
    this.income = 0,
    this.expense = 0,
    this.transferIn = 0,
    this.transferOut = 0,
    this.adjustmentIncrease = 0,
    this.adjustmentDecrease = 0,
    this.excludedIncome = 0,
    this.excludedExpense = 0,
    this.currency = 'VND',
    this.count = 0,
  });

  double get net => income - expense;

  bool get hasTransfers => transferIn != 0 || transferOut != 0;

  bool get hasAdjustments => adjustmentIncrease != 0 || adjustmentDecrease != 0;

  @override
  List<Object?> get props => [
        income,
        expense,
        transferIn,
        transferOut,
        adjustmentIncrease,
        adjustmentDecrease,
        excludedIncome,
        excludedExpense,
        currency,
        count,
      ];
}

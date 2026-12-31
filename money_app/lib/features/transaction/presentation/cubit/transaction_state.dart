part of 'transaction_cubit.dart';

abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;

  /// Ví đang lọc; null = đang xem gộp mọi ví.
  final String? walletId;

  /// Khoảng thời gian đang xem; cả hai null = toàn bộ lịch sử.
  /// [end] null mà [start] có giá trị nghĩa là "từ mốc đó trở về sau" (kỳ tương lai).
  final DateTime? start;
  final DateTime? end;

  final String currency;

  final double totalIncome;
  final double totalExpense;

  /// Hai vế chuyển ví trong kỳ, **không** nằm trong hai tổng trên. Cần để phần tóm tắt
  /// giải thích được vì sao danh sách có dòng cộng tiền mà "tiền vào" bằng 0.
  final double totalTransferIn;
  final double totalTransferOut;

  /// Điều chỉnh số dư trong kỳ, cùng lý do với [totalTransferIn]/[totalTransferOut]:
  /// không phải thu nhập/chi tiêu thật nên đứng ngoài hai tổng trên.
  final double totalAdjustmentIncrease;
  final double totalAdjustmentDecrease;

  /// Khoản không tính vào báo cáo trong kỳ, cùng lý do như trên.
  final double totalExcludedIncome;
  final double totalExcludedExpense;

  /// Tổng số giao dịch của phạm vi (không phải số dòng đang hiển thị).
  final int totalCount;

  /// Đang tải thêm trang tiếp theo — dùng để hiện vòng quay ở cuối danh sách.
  final bool isLoadingMore;

  const TransactionLoaded({
    required this.transactions,
    this.walletId,
    this.start,
    this.end,
    this.currency = 'VND',
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.totalTransferIn = 0,
    this.totalTransferOut = 0,
    this.totalAdjustmentIncrease = 0,
    this.totalAdjustmentDecrease = 0,
    this.totalExcludedIncome = 0,
    this.totalExcludedExpense = 0,
    this.totalCount = 0,
    this.isLoadingMore = false,
  });

  double get net => totalIncome - totalExpense;

  bool get hasTransfers => totalTransferIn != 0 || totalTransferOut != 0;

  bool get hasAdjustments =>
      totalAdjustmentIncrease != 0 || totalAdjustmentDecrease != 0;

  bool get hasExcluded => totalExcludedIncome != 0 || totalExcludedExpense != 0;

  /// Còn giao dịch chưa tải về hay không.
  bool get hasMore => transactions.length < totalCount;

  bool get isAllTime => start == null && end == null;

  TransactionLoaded copyWith({
    List<Transaction>? transactions,
    bool? isLoadingMore,
  }) =>
      TransactionLoaded(
        transactions: transactions ?? this.transactions,
        walletId: walletId,
        start: start,
        end: end,
        currency: currency,
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        totalTransferIn: totalTransferIn,
        totalTransferOut: totalTransferOut,
        totalAdjustmentIncrease: totalAdjustmentIncrease,
        totalAdjustmentDecrease: totalAdjustmentDecrease,
        totalExcludedIncome: totalExcludedIncome,
        totalExcludedExpense: totalExcludedExpense,
        totalCount: totalCount,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );

  @override
  List<Object?> get props => [
        transactions,
        walletId,
        start,
        end,
        currency,
        totalIncome,
        totalExpense,
        totalTransferIn,
        totalTransferOut,
        totalAdjustmentIncrease,
        totalAdjustmentDecrease,
        totalExcludedIncome,
        totalExcludedExpense,
        totalCount,
        isLoadingMore,
      ];
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}

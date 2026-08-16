import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

// State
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
    this.totalCount = 0,
    this.isLoadingMore = false,
  });

  double get net => totalIncome - totalExpense;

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

// Cubit
class TransactionCubit extends Cubit<TransactionState> {
  /// Số giao dịch tải mỗi lần. Danh sách gom nhóm theo ngày nên trang quá nhỏ sẽ
  /// liên tục cắt ngang một ngày; 50 là mức cân bằng giữa tốc độ mở màn và số lần tải.
  static const int _pageSize = 50;

  final TransactionRepository _repository;

  /// Kết quả của từng kỳ đã xem, giữ trong bộ nhớ để quay lại tab cũ là hiện ngay.
  /// Không có cache thì mỗi lần đổi tab màn hình trắng xoá rồi chờ hai lượt gọi API.
  final Map<String, TransactionLoaded> _cache = {};

  /// Ví đang lọc; null = xem gộp mọi ví.
  String? _walletId;

  /// Khoảng đang lọc; cả hai null = toàn bộ lịch sử (mặc định khi mở sổ giao dịch).
  DateTime? _start;
  DateTime? _end;

  int _page = 1;

  TransactionCubit(this._repository) : super(TransactionInitial());

  String? get walletId => _walletId;
  DateTime? get start => _start;
  DateTime? get end => _end;

  /// Nạp sổ giao dịch cho một kỳ.
  ///
  /// [end] null kèm [start] có giá trị = "từ mốc đó trở về sau", dùng cho kỳ tương lai.
  /// Cả hai null = toàn bộ lịch sử.
  Future<void> loadTransactions({
    String? walletId,
    bool allWallets = false,
    DateTime? start,
    DateTime? end,
    bool forceRefresh = false,
  }) async {
    if (allWallets) {
      _walletId = null;
    } else if (walletId != null) {
      _walletId = walletId;
    }

    _start = start;
    _end = end;
    _page = 1;

    final key = _cacheKey();
    final cached = _cache[key];

    if (cached != null && !forceRefresh) {
      // Hiện ngay dữ liệu cũ rồi mới lặng lẽ tải lại — đổi tab không còn nháy trắng.
      emit(cached);
    } else {
      emit(TransactionLoading());
    }

    try {
      final transactions = await _repository.getTransactions(
        walletId: _walletId,
        startDate: _start,
        endDate: _end,
        page: _page,
        pageSize: _pageSize,
      );

      // Tổng do server tính trên toàn bộ phạm vi; cộng ở client chỉ ra số của trang đầu.
      final totals = await _repository.getTotals(
        walletId: _walletId,
        startDate: _start,
        endDate: _end,
      );

      final loaded = TransactionLoaded(
        transactions: transactions,
        walletId: _walletId,
        start: _start,
        end: _end,
        currency: totals.currency,
        totalIncome: totals.income,
        totalExpense: totals.expense,
        totalCount: totals.count,
      );

      _cache[key] = loaded;

      // Người dùng có thể đã vuốt sang kỳ khác trong lúc chờ mạng; kết quả cũ về sau
      // thì chỉ cất vào cache, không đè lên màn hình đang xem.
      if (key == _cacheKey()) emit(loaded);
    } catch (e) {
      // Đang có dữ liệu cũ thì giữ nguyên, đừng đá người dùng sang màn hình lỗi.
      if (cached == null) emit(TransactionError(e.toString()));
    }
  }

  /// Khoá cache theo đúng bộ lọc đang xem.
  String _cacheKey() =>
      '${_walletId ?? 'all'}|${_start?.toIso8601String() ?? ''}|${_end?.toIso8601String() ?? ''}';

  /// Dữ liệu đã đổi (thêm/sửa/xoá/chuyển tiền) thì mọi kỳ đều có thể sai — bỏ hết cache.
  void _invalidateCache() => _cache.clear();

  /// Tải thêm trang kế tiếp và nối vào danh sách đang hiển thị.
  Future<void> loadMore() async {
    final current = state;
    if (current is! TransactionLoaded) return;
    if (current.isLoadingMore || !current.hasMore) return;

    emit(current.copyWith(isLoadingMore: true));

    try {
      final next = await _repository.getTransactions(
        walletId: _walletId,
        startDate: _start,
        endDate: _end,
        page: _page + 1,
        pageSize: _pageSize,
      );

      _page++;
      final merged = current.copyWith(
        transactions: [...current.transactions, ...next],
        isLoadingMore: false,
      );

      _cache[_cacheKey()] = merged;
      emit(merged);
    } catch (e) {
      // Tải thêm hỏng thì giữ nguyên phần đã có, không đá người dùng về màn hình lỗi.
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  /// Ném lại lỗi cho màn hình gọi: form cần biết để giữ nguyên dữ liệu người dùng
  /// vừa nhập thay vì đóng đi và mất trắng.
  Future<void> addTransaction(Map<String, dynamic> data) async {
    await _repository.createTransaction(data);
    _invalidateCache();
    await loadTransactions(start: _start, end: _end, forceRefresh: true);
  }

  Future<void> updateTransaction(String id, Map<String, dynamic> data) async {
    try {
      await _repository.updateTransaction(id, data);
      _invalidateCache();
      await loadTransactions(start: _start, end: _end, forceRefresh: true);
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _repository.deleteTransaction(id);
      _invalidateCache();
      await loadTransactions(start: _start, end: _end, forceRefresh: true);
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  /// Chuyển tiền giữa hai ví rồi nạp lại danh sách.
  /// Ném lại lỗi cho form xử lý, giống addTransaction.
  Future<void> transfer(Map<String, dynamic> data) async {
    await _repository.createTransfer(data);
    _invalidateCache();
    await loadTransactions(start: _start, end: _end, forceRefresh: true);
  }
}
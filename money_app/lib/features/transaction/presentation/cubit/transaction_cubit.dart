import 'dart:async';

import 'package:flutter/foundation.dart';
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

  /// Bao lâu thì một kỳ đã tải được coi là còn dùng được mà không cần gọi lại API.
  ///
  /// Không có ngưỡng này thì mỗi lần vuốt qua vuốt lại đều bắn thêm hai request cho
  /// cùng một kỳ vừa tải xong — nạp trước bao nhiêu cũng vô nghĩa. Dữ liệu do chính
  /// người dùng đổi thì đã có [_invalidateCache] lo, nên hai phút là thoải mái.
  static const Duration _freshFor = Duration(minutes: 2);

  /// Kết quả của từng kỳ đã xem, giữ trong bộ nhớ để quay lại tab cũ là hiện ngay.
  /// Không có cache thì mỗi lần đổi tab màn hình trắng xoá rồi chờ hai lượt gọi API.
  final Map<String, TransactionLoaded> _cache = {};

  /// Lúc mỗi kỳ được tải xong, để biết còn tươi hay đã cần gọi lại.
  final Map<String, DateTime> _fetchedAt = {};

  /// Số trang đã tải của từng kỳ. Không nhớ thì quay lại một kỳ từng bấm "tải thêm"
  /// sẽ đếm lại từ trang 1 và nối trùng dữ liệu vào danh sách.
  final Map<String, int> _pages = {};

  /// Lượt tải đang bay trên đường của từng kỳ.
  ///
  /// Giữ cả Future chứ không chỉ đánh dấu "đang bận": người gọi thứ hai phải **chờ**
  /// lượt đang chạy chứ không được bỏ đi tay không. Trước đây chỉ có một Set và người
  /// gọi thứ hai lặng lẽ thoát, nên nó thấy cache rỗng rồi kết luận là tải hỏng —
  /// lưu giao dịch thứ hai là màn hình nhảy sang "Không tải được giao dịch".
  final Map<String, Future<void>> _inFlight = {};

  /// Tăng mỗi khi cache đổi.
  ///
  /// State của cubit chỉ mô tả kỳ đang xem, nên các trang nằm kề — vốn đọc thẳng cache —
  /// không có cách nào biết dữ liệu của mình vừa về. Đây là tín hiệu để chúng vẽ lại.
  final ValueNotifier<int> cacheRevision = ValueNotifier(0);

  /// Ví đang lọc; null = xem gộp mọi ví.
  String? _walletId;

  /// Khoảng đang lọc; cả hai null = toàn bộ lịch sử (mặc định khi mở sổ giao dịch).
  DateTime? _start;
  DateTime? _end;

  int _page = 1;

  StreamSubscription<void>? _localChangesSub;
  Timer? _localChangesDebounce;

  /// Gom các tín hiệu đổi dữ liệu dồn dập thành một lượt nạp.
  ///
  /// Một thao tác xoá sinh ra nhiều lượt ghi xuống SQLite: xoá bản ghi, xếp vào hàng
  /// đợi, gửi lên server xong lại đánh dấu đã đồng bộ. Mỗi lượt ghi bắn một tín hiệu,
  /// và nạp lại theo từng cái thì màn hình chớp mấy lần liền cho một thao tác.
  static const Duration _localChangesWindow = Duration(milliseconds: 400);

  /// [localChanges] bắn mỗi khi dữ liệu trong máy đổi — chủ yếu là sau một lượt đồng bộ.
  ///
  /// An toàn để nghe vì đường đọc của repository nay là đọc thuần: nạp lại không gọi
  /// mạng, không ghi gì xuống SQLite, nên không tự kích hoạt chính mình.
  TransactionCubit(this._repository, {Stream<void>? localChanges})
      : super(TransactionInitial()) {
    _localChangesSub = localChanges?.listen((_) {
      _localChangesDebounce?.cancel();
      _localChangesDebounce = Timer(_localChangesWindow, _onLocalChanged);
    });
  }

  Future<void> _onLocalChanged() async {
    if (isClosed) return;

    _invalidateCache();

    if (state is! TransactionLoaded) return;

    await loadTransactions(
      walletId: _walletId,
      allWallets: _walletId == null,
      start: _start,
      end: _end,
    );
  }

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

    final key = _cacheKey();
    final cached = _cache[key];

    // Trang đã tải tới đâu là thuộc về từng kỳ, không phải một biến đếm dùng chung.
    _page = cached == null ? 1 : (_pages[key] ?? 1);

    // Màn hình có thể đã đóng trong lúc chờ: người dùng bấm lưu rồi thoát ngay.
    if (isClosed) return;

    if (cached != null) {
      // Hiện ngay dữ liệu cũ rồi mới lặng lẽ tải lại — đổi tab không còn nháy trắng.
      emit(cached);

      // Vừa tải xong cách đây chưa lâu thì khỏi gọi lại: đây là thứ khiến vuốt qua
      // vuốt lại giữa vài kỳ trở nên tức thì thay vì lần nào cũng chờ mạng.
      if (!forceRefresh && _isFresh(key)) return;
    } else {
      emit(TransactionLoading());
    }

    await _fetchInto(key,
        walletId: _walletId, start: _start, end: _end, forceRefresh: forceRefresh);

    // Không có dữ liệu cũ mà tải cũng hỏng thì mới đưa người dùng sang màn hình lỗi.
    if (cached == null && _cache[key] == null && key == _cacheKey() && !isClosed) {
      emit(const TransactionError('Không tải được giao dịch'));
    }
  }

  /// Tải sẵn một kỳ vào cache mà không đụng tới kỳ đang hiển thị.
  ///
  /// Màn hình gọi hàm này cho hai kỳ nằm kề bên, nên lúc người dùng vuốt sang thì dữ
  /// liệu đã nằm sẵn trong bộ nhớ và hiện ra ngay, không phải chờ hai lượt gọi API.
  Future<void> prefetch({
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) async {
    final key = _keyFor(walletId, start, end);

    // Đã có sẵn và còn tươi, hoặc đang trên đường về — không việc gì phải gọi thêm.
    if (_isFresh(key)) return;

    await _fetchInto(key, walletId: walletId, start: start, end: end);
  }

  /// Gọi API cho một kỳ rồi cất vào cache. Chỉ hiển thị nếu kỳ đó đúng là kỳ người
  /// dùng đang xem — kết quả nạp trước hoặc kết quả về muộn không được đè lên màn hình.
  Future<void> _fetchInto(
    String key, {
    required String? walletId,
    required DateTime? start,
    required DateTime? end,
    bool forceRefresh = false,
  }) {
    // Đã có lượt cho đúng kỳ này thì dùng chung, đừng gọi API lần nữa. Trừ khi người
    // dùng chủ động tải lại — lúc đó phải đi mạng thật, không nhận lại kết quả cũ.
    final running = _inFlight[key];
    if (running != null && !forceRefresh) return running;

    final future =
        _doFetch(key, walletId: walletId, start: start, end: end, forceRefresh: forceRefresh);
    _inFlight[key] = future;

    return future.whenComplete(() {
      // Chỉ dọn nếu vẫn là lượt của mình: một lượt forceRefresh có thể đã thay chỗ.
      if (identical(_inFlight[key], future)) _inFlight.remove(key);
    });
  }

  Future<void> _doFetch(
    String key, {
    required String? walletId,
    required DateTime? start,
    required DateTime? end,
    bool forceRefresh = false,
  }) async {
    try {
      final transactions = await _repository.getTransactions(
        walletId: walletId,
        startDate: start,
        endDate: end,
        page: 1,
        pageSize: _pageSize,
        // Repository trả ngay dữ liệu trong máy; chỉ khi người dùng chủ động tải lại
        // mới bắt nó chờ mạng, không thì bấm "tải lại" chỉ nhận lại đúng cái vừa xem.
        forceRefresh: forceRefresh,
      );

      // Tổng do server tính trên toàn bộ phạm vi; cộng ở client chỉ ra số của trang đầu.
      final totals = await _repository.getTotals(
        walletId: walletId,
        startDate: start,
        endDate: end,
      );

      final loaded = TransactionLoaded(
        transactions: transactions,
        walletId: walletId,
        start: start,
        end: end,
        currency: totals.currency,
        totalIncome: totals.income,
        totalExpense: totals.expense,
        totalCount: totals.count,
      );

      _cache[key] = loaded;
      _fetchedAt[key] = DateTime.now();
      _pages[key] = 1;
      _bumpRevision();

      if (key == _cacheKey() && !isClosed) {
        _page = 1;
        emit(loaded);
      }
    } catch (_) {
      // Nuốt lỗi ở đây là cố ý: nạp trước hỏng thì người dùng không cần biết, còn kỳ
      // đang xem thì loadTransactions tự quyết định có báo lỗi hay không.
    }
  }

  bool _isFresh(String key) {
    final at = _fetchedAt[key];
    return at != null && DateTime.now().difference(at) < _freshFor;
  }

  /// Dữ liệu đã có sẵn của một kỳ bất kỳ, không nhất thiết là kỳ đang xem.
  ///
  /// Màn hình dùng hàm này để vẽ các trang nằm kề ngay giữa lúc vuốt — nếu chúng đọc
  /// state của cubit thì cả ba trang đều hiện số liệu của kỳ đang xem.
  TransactionLoaded? cachedFor({
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) =>
      _cache[_keyFor(walletId, start, end)];

  /// Khoá cache theo đúng bộ lọc đang xem.
  String _cacheKey() => _keyFor(_walletId, _start, _end);

  static String _keyFor(String? walletId, DateTime? start, DateTime? end) =>
      '${walletId ?? 'all'}|${start?.toIso8601String() ?? ''}|${end?.toIso8601String() ?? ''}';

  /// Dữ liệu đã đổi (thêm/sửa/xoá/chuyển tiền) thì mọi kỳ đều có thể sai.
  ///
  /// Đánh dấu tất cả là cũ nhưng **giữ lại nội dung**: xoá sạch thì lượt nạp kế tiếp
  /// thấy cache rỗng và bật màn hình chờ, tức là chớp trắng sau mỗi thao tác nhỏ. Giữ
  /// lại thì người dùng nhìn số cũ thêm vài chục mili giây rồi nó tự thay bằng số mới.
  void _invalidateCache() {
    _fetchedAt.clear();
    _pages.clear();
    _bumpRevision();
  }

  /// Nạp lại ngay lập tức, bỏ qua ngưỡng "còn tươi" nhưng **không gọi mạng**.
  ///
  /// Dùng sau mỗi lần ghi, và cho cả thay đổi xảy ra ngoài cubit này (màn chi tiết xoá
  /// qua repository). Không có nó thì lượt nạp sau đó trúng cache còn tươi và trả lại
  /// danh sách cũ y nguyên.
  ///
  /// Cố ý không dùng forceRefresh: ghi xong là SQLite đã có dữ liệu mới và đó là thứ
  /// màn hình hiển thị. Bắt nút Lưu chờ thêm một lượt GET nữa chỉ để nhận lại đúng
  /// những gì vừa ghi là làm người dùng đứng nhìn nút quay, mạng chậm thì chờ càng lâu.
  /// Việc đẩy lên server đã có hàng đợi lo.
  Future<void> reloadNow() {
    _invalidateCache();

    return loadTransactions(
      walletId: _walletId,
      allWallets: _walletId == null,
      start: _start,
      end: _end,
    );
  }

  /// Một lượt tải có thể về sau khi màn hình đã đóng; bắn tín hiệu lúc đó là dùng
  /// ChangeNotifier đã huỷ.
  void _bumpRevision() {
    if (!isClosed) cacheRevision.value++;
  }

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

      final key = _cacheKey();
      _cache[key] = merged;
      _pages[key] = _page;
      _bumpRevision();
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
    await reloadNow();
  }

  /// Ném lại lỗi cho form xử lý, giống [addTransaction]: nuốt lỗi rồi emit
  /// TransactionError thì form đóng lại và người dùng mất phần vừa sửa.
  Future<void> updateTransaction(String id, Map<String, dynamic> data) async {
    await _repository.updateTransaction(id, data);
    await reloadNow();
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _repository.deleteTransaction(id);
      await reloadNow();
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  /// Chuyển tiền giữa hai ví rồi nạp lại danh sách.
  /// Ném lại lỗi cho form xử lý, giống addTransaction.
  Future<void> transfer(Map<String, dynamic> data) async {
    await _repository.createTransfer(data);
    await reloadNow();
  }

  @override
  Future<void> close() {
    _localChangesDebounce?.cancel();
    _localChangesSub?.cancel();

    // isClosed còn false ở lần gọi đầu; lần gọi thứ hai bỏ qua để không huỷ hai lần.
    if (!isClosed) cacheRevision.dispose();

    return super.close();
  }
}

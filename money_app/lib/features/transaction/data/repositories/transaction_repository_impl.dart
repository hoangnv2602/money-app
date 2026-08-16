import 'dart:async';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transaction_totals.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../../../transaction/data/datasources/transaction_local_datasource.dart';

/// Đọc từ máy trước, gọi mạng sau.
///
/// Trước đây luôn chờ mạng rồi mới hiện, mất mạng là màn hình lỗi dù dữ liệu đã nằm sẵn
/// trong SQLite. Nay trả ngay dữ liệu trong máy và làm mới ở nền; số liệu tổng hợp cũng
/// tính tại máy nên không còn phụ thuộc API.
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;
  final TransactionLocalDataSource localDataSource;
  final FinanceService financeService;

  TransactionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.financeService,
  });

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) {
      await _refresh(
        walletId: walletId,
        startDate: startDate,
        endDate: endDate,
        page: page,
        pageSize: pageSize,
      );
    }

    final cached = await localDataSource.getTransactions(
      walletId: walletId,
      startDate: startDate,
      endDate: endDate,
    );

    // Có sẵn thì hiện ngay và làm mới ở nền cho lượt đọc sau. Màn hình chưa nghe
    // FinanceService.watchChanges nên dữ liệu mới về chỉ hiện ở lần nạp kế tiếp —
    // nghe được thì phải tránh vòng lặp: mỗi lượt ghi lại kích hoạt một lượt đọc mới.
    if (cached.isNotEmpty) {
      if (!forceRefresh) {
        unawaited(
          _refreshQuietly(
            walletId: walletId,
            startDate: startDate,
            endDate: endDate,
            page: page,
            pageSize: pageSize,
          ),
        );
      }

      return cached;
    }

    // Chưa có gì trong máy thì buộc phải chờ mạng — và nếu mạng cũng hỏng thì để lỗi
    // nổi lên, đừng giả vờ là người dùng không có giao dịch nào.
    return _refresh(
      walletId: walletId,
      startDate: startDate,
      endDate: endDate,
      page: page,
      pageSize: pageSize,
    );
  }

  /// Làm mới ở nền: hỏng thì im lặng bỏ qua, vì người dùng đang xem dữ liệu cũ và
  /// không có gì để họ phải xử lý. Không nuốt ở đây thì mất mạng sẽ đẩy ra một lỗi
  /// async không ai bắt.
  Future<void> _refreshQuietly({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    required int page,
    required int pageSize,
  }) async {
    try {
      await _refresh(
        walletId: walletId,
        startDate: startDate,
        endDate: endDate,
        page: page,
        pageSize: pageSize,
      );
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }

  Future<List<Transaction>> _refresh({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    required int page,
    required int pageSize,
  }) async {
    final transactions = await remoteDataSource.getTransactions(
      walletId: walletId,
      startDate: startDate,
      endDate: endDate,
      page: page,
      pageSize: pageSize,
    );

    await localDataSource.saveTransactions(transactions);
    return transactions;
  }

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // Tính tại máy, không hỏi API nữa. Đây là chỗ từng làm sổ giao dịch trắng trơn khi
    // mất mạng: danh sách đã có trong cache nhưng phần tổng thì không.
    final totals = await financeService.totals(
      walletId: walletId,
      start: startDate,
      end: endDate,
    );

    return TransactionTotals(
      income: Money.fromStorage(totals.income),
      expense: Money.fromStorage(totals.expense),
      currency: await financeService.resolveCurrency(walletId),
      count: totals.count,
    );
  }

  @override
  Future<Transaction> getTransaction(String id) async {
    try {
      return await remoteDataSource.getTransaction(id);
    } catch (e) {
      final cached = await localDataSource.getTransaction(id);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<Transaction> createTransaction(Map<String, dynamic> data) async {
    final result = await remoteDataSource.createTransaction(
      walletId: data['walletId'] as String,
      categoryId: data['categoryId'] as String,
      description: data['description'] as String,
      amount: (data['amount'] as num).toDouble(),
      transactionType: data['transactionType'] as int,
      transactionDate: data['transactionDate'] as DateTime,
      note: data['note'] as String?,
    );
    await localDataSource.saveTransaction(result);
    return result;
  }

  @override
  Future<void> createTransfer(Map<String, dynamic> data) async {
    await remoteDataSource.createTransfer(
      fromWalletId: data['fromWalletId'] as String,
      toWalletId: data['toWalletId'] as String,
      amount: (data['amount'] as num).toDouble(),
      receivedAmount: (data['receivedAmount'] as num?)?.toDouble(),
      transactionDate: data['transactionDate'] as DateTime,
      description: data['description'] as String?,
      note: data['note'] as String?,
    );
  }

  @override
  Future<Transaction> updateTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    return remoteDataSource.updateTransaction(id, data);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await remoteDataSource.deleteTransaction(id);
    await localDataSource.deleteTransaction(id);
  }
}

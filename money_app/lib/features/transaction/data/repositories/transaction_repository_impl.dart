import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/sync/dao/sync_dao.dart';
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
  final SyncDao outbox;

  /// Gọi sau khi xếp hàng xong, để thử gửi ngay nếu đang có mạng.
  final Future<void> Function()? onQueued;

  final Uuid _uuid = const Uuid();

  TransactionRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.financeService,
    required this.outbox,
    this.onQueued,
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

    // Không gọi mạng ở đây. Trước đây mỗi lượt đọc bắn thêm một lượt làm mới nền,
    // mà lượt làm mới ghi xuống SQLite lại bắn sự kiện đổi dữ liệu -> màn hình đọc lại
    // -> làm mới lần nữa: vòng lặp vô tận. Kéo dữ liệu về nay là việc của SyncEngine,
    // đọc chỉ là đọc.
    if (cached.isNotEmpty) {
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

  /// Ghi vào máy trước, xếp hàng gửi sau.
  ///
  /// Không chờ server: người dùng bấm lưu lúc không có mạng vẫn phải thấy giao dịch
  /// xuất hiện ngay. Id sinh tại máy nên bản ghi tồn tại đầy đủ trước khi server biết
  /// tới nó, và khi hàng đợi gửi lên thì server nhận đúng id đó.
  @override
  Future<Transaction> createTransaction(Map<String, dynamic> data) async {
    final id = data['id'] as String? ?? _uuid.v4();

    final transaction = Transaction(
      id: id,
      walletId: data['walletId'] as String,
      categoryId: data['categoryId'] as String?,
      description: data['description'] as String,
      amount: (data['amount'] as num).toDouble(),
      type: TransactionTypeExtension.fromValue(data['transactionType'] as int),
      transactionDate: data['transactionDate'] as DateTime,
      note: data['note'] as String?,
      createdAt: DateTime.now(),
    );

    await localDataSource.saveTransaction(transaction, isSynced: false);

    await outbox.queueForSync(
      entityType: 'transaction',
      entityId: id,
      actionType: SyncActionType.create,
      payload: {
        'id': id,
        'walletId': transaction.walletId,
        'categoryId': transaction.categoryId,
        'description': transaction.description,
        'amount': transaction.amount,
        'transactionType': transaction.type.value,
        'transactionDate': transaction.transactionDate.toUtc().toIso8601String(),
        'note': transaction.note,
      },
    );

    // Có mạng thì gửi đi luôn cho người dùng thấy dấu "đã đồng bộ" sớm; không có thì
    // thôi, hàng đợi vẫn giữ nguyên và lượt đồng bộ sau sẽ lo.
    unawaited(_flushQuietly());

    return transaction;
  }

  Future<void> _flushQuietly() async {
    try {
      await onQueued?.call();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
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

  /// Sửa cũng đi qua hàng đợi như tạo và xoá.
  ///
  /// Gọi thẳng API thì sửa lúc không có mạng là báo lỗi, trong khi tạo và xoá vẫn chạy
  /// — cùng một màn hình mà ba thao tác cư xử khác nhau.
  @override
  Future<Transaction> updateTransaction(
    String id,
    Map<String, dynamic> data,
  ) async {
    final current = await localDataSource.getTransaction(id);

    final updated = Transaction(
      id: id,
      walletId: data['walletId'] as String? ?? current?.walletId ?? '',
      categoryId: data['categoryId'] as String? ?? current?.categoryId,
      description: data['description'] as String? ?? current?.description ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? current?.amount ?? 0,
      type: data['transactionType'] == null
          ? (current?.type ?? TransactionType.expense)
          : TransactionTypeExtension.fromValue(data['transactionType'] as int),
      transactionDate:
          data['transactionDate'] as DateTime? ?? current?.transactionDate ?? DateTime.now(),
      note: data['note'] as String?,
      createdAt: current?.createdAt ?? DateTime.now(),
    );

    await localDataSource.saveTransaction(updated, isSynced: false);

    await outbox.queueForSync(
      entityType: 'transaction',
      entityId: id,
      actionType: SyncActionType.update,
      payload: {
        'walletId': updated.walletId,
        'categoryId': updated.categoryId,
        'description': updated.description,
        'amount': updated.amount,
        'transactionType': updated.type.value,
        'transactionDate': updated.transactionDate.toUtc().toIso8601String(),
        'note': updated.note,
      },
    );

    unawaited(_flushQuietly());
    return updated;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await localDataSource.deleteTransaction(id);

    await outbox.queueForSync(
      entityType: 'transaction',
      entityId: id,
      actionType: SyncActionType.delete,
      payload: const {},
    );

    unawaited(_flushQuietly());
  }
}

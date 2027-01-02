import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/requests/create_transaction_request.dart';
import '../../domain/requests/create_transfer_request.dart';
import '../../domain/requests/update_transaction_request.dart';
import '../../domain/entities/transaction_totals.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_datasource.dart';
import '../../../transaction/data/datasources/transaction_local_datasource.dart';
import '../../../../core/locale/app_text.dart';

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

  late final OfflineWriter _writer = OfflineWriter(outbox, () async => onQueued?.call());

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
    if (cached.isNotEmpty || await outbox.hasSynced()) {
      return cached;
    }

    // Máy chưa đồng bộ lần nào thì buộc phải chờ mạng — và nếu mạng cũng hỏng thì để lỗi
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

    // Đọc lại từ máy thay vì trả thẳng kết quả của API: chỗ gọi hỏi một phạm vi, và
    // phải nhận đúng phạm vi đó. Trả thẳng thì bất cứ lệch nào ở tầng mạng cũng biến
    // thành giao dịch lạ nằm trong kỳ người dùng đang xem.
    return localDataSource.getTransactions(
      walletId: walletId,
      startDate: startDate,
      endDate: endDate,
    );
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
      transferIn: Money.fromStorage(totals.transferIn),
      transferOut: Money.fromStorage(totals.transferOut),
      adjustmentIncrease: Money.fromStorage(totals.adjustmentIncrease),
      adjustmentDecrease: Money.fromStorage(totals.adjustmentDecrease),
      currency: await financeService.resolveCurrency(walletId),
      excludedIncome: Money.fromStorage(totals.excludedIncome),
      excludedExpense: Money.fromStorage(totals.excludedExpense),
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
  Future<Transaction> createTransaction(CreateTransactionRequest request) async {
    final withId = request.id != null
        ? request
        : CreateTransactionRequest(
            id: _uuid.v4(),
            walletId: request.walletId,
            categoryId: request.categoryId,
            description: request.description,
            amount: request.amount,
            transactionType: request.transactionType,
            transactionDate: request.transactionDate,
            note: request.note,
            counterparty: request.counterparty,
            dueDate: request.dueDate,
            excludeFromReport: request.excludeFromReport,
            eventId: request.eventId,
            billId: request.billId,
            billDueDate: request.billDueDate,
          );

    final transaction = Transaction(
      id: withId.id!,
      walletId: withId.walletId,
      categoryId: withId.categoryId,
      description: withId.description,
      amount: withId.amount,
      type: TransactionTypeExtension.fromValue(withId.transactionType),
      transactionDate: withId.transactionDate,
      note: withId.note,
      counterparty: withId.counterparty,
      dueDate: withId.dueDate,
      excludeFromReport: withId.excludeFromReport,
      eventId: withId.eventId,
      createdAt: DateTime.now(),
    );

    await localDataSource.saveTransaction(transaction, isSynced: false);

    await outbox.queueForSync(
      entityType: 'transaction',
      entityId: transaction.id,
      actionType: SyncActionType.create,
      payload: withId.toJson(),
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

  /// Có mạng thì gọi thẳng để lời từ chối hiện ngay trên form; mất mạng thì ghi hai vế tại
  /// máy rồi xếp hàng. Kết quả luôn lưu xuống máy, vì màn hình chỉ đọc SQLite.
  @override
  Future<void> createTransfer(CreateTransferRequest request) {
    final withIds = request.withIds(
      request.outgoingId ?? _uuid.v4(),
      request.incomingId ?? _uuid.v4(),
    );

    return _writer.write<void>(
      entityType: 'transfer',
      entityId: withIds.outgoingId!,
      action: SyncActionType.create,
      payload: withIds.toJson(),
      online: () async =>
          localDataSource.saveTransactions(await remoteDataSource.createTransfer(withIds)),
      offline: () => localDataSource.saveTransactions(_transferLegs(withIds), isSynced: false),
    );
  }

  /// Giống `TransactionService.CreateTransferAsync` bên api/, kể cả nhãn mặc định và việc lấy
  /// id vế đi làm mã nhóm.
  static List<Transaction> _transferLegs(CreateTransferRequest request) {
    final description = request.description?.trim() ?? '';

    Transaction leg({
      required String id,
      required String walletId,
      required String counterWalletId,
      required double amount,
      required TransactionType type,
      required String label,
    }) =>
        Transaction(
          id: id,
          walletId: walletId,
          counterWalletId: counterWalletId,
          transferGroupId: request.outgoingId,
          description: description.isEmpty ? label : request.description!,
          amount: amount,
          type: type,
          transactionDate: request.transactionDate,
          note: request.note,
          createdAt: DateTime.now(),
        );

    return [
      leg(
        id: request.outgoingId!,
        walletId: request.fromWalletId,
        counterWalletId: request.toWalletId,
        amount: request.amount,
        type: TransactionType.transferOut,
        label: appText.transfer,
      ),
      leg(
        id: request.incomingId!,
        walletId: request.toWalletId,
        counterWalletId: request.fromWalletId,
        amount: request.receivedAmount ?? request.amount,
        type: TransactionType.transferIn,
        label: appText.transferInTitle,
      ),
    ];
  }

  /// Sửa cũng đi qua hàng đợi như tạo và xoá.
  ///
  /// Gọi thẳng API thì sửa lúc không có mạng là báo lỗi, trong khi tạo và xoá vẫn chạy
  /// — cùng một màn hình mà ba thao tác cư xử khác nhau.
  @override
  Future<Transaction> updateTransaction(
    String id,
    UpdateTransactionRequest request,
  ) async {
    final current = await localDataSource.getTransaction(id);

    final type = request.transactionType == null
        ? (current?.type ?? TransactionType.expense)
        : TransactionTypeExtension.fromValue(request.transactionType!);
    final counterparty = request.counterparty ?? current?.counterparty;
    final dueDate = request.dueDate ?? current?.dueDate;
    final note = request.note ?? current?.note;
    final eventId = request.eventId ?? current?.eventId;

    final updated = Transaction(
      id: id,
      walletId: request.walletId ?? current?.walletId ?? '',
      categoryId: request.categoryId ?? current?.categoryId,
      description: request.description ?? current?.description ?? '',
      amount: request.amount ?? current?.amount ?? 0,
      type: type,
      transactionDate:
          request.transactionDate ?? current?.transactionDate ?? DateTime.now(),
      note: (note?.isEmpty ?? true) ? null : note,
      counterparty: type.isDebt && (counterparty?.isNotEmpty ?? false) ? counterparty : null,
      dueDate: type.isDebt && dueDate != UpdateTransactionRequest.clearDueDate ? dueDate : null,
      createdByName: current?.createdByName,
      excludeFromReport: request.excludeFromReport ?? current?.excludeFromReport ?? false,
      eventId: eventId == UpdateTransactionRequest.clearEvent ? null : eventId,
      createdAt: current?.createdAt ?? DateTime.now(),
    );

    // Gửi trạng thái sau khi gộp, không gửi nguyên request: hàng đợi có thể chạy rất
    // lâu sau, và bản ghi trong máy đã là bản đúng.
    await localDataSource.saveTransaction(updated, isSynced: false);

    await outbox.queueForSync(
      entityType: 'transaction',
      entityId: id,
      actionType: SyncActionType.update,
      payload: UpdateTransactionRequest(
        walletId: updated.walletId,
        categoryId: updated.categoryId,
        description: updated.description,
        amount: updated.amount,
        transactionType: updated.type.value,
        transactionDate: updated.transactionDate.toUtc(),
        // Máy chưa có bản ghi thì không biết ghi chú cũ, gửi rỗng là xoá nhầm của server.
        note: note ?? (current == null ? null : ''),
        counterparty: updated.counterparty ?? '',
        dueDate: updated.dueDate ?? UpdateTransactionRequest.clearDueDate,
        // Cùng lý do với ghi chú: máy chưa có bản ghi thì không biết giá trị cũ.
        excludeFromReport: current == null ? request.excludeFromReport : updated.excludeFromReport,
        eventId: current == null
            ? request.eventId
            : updated.eventId ?? UpdateTransactionRequest.clearEvent,
      ).toJson(),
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

import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/sync/dao/sync_dao.dart';
import '../../transaction/data/datasources/transaction_local_datasource.dart';
import '../../transaction/domain/entities/transaction.dart';
import '../../transaction/domain/requests/create_transaction_request.dart';
import '../domain/transaction_import_repository.dart';

/// Ghi hàng loạt trong một database transaction: tắt app giữa chừng mà mới được nửa file
/// thì người dùng không biết phải nhập lại từ đâu.
class TransactionImportRepositoryImpl implements TransactionImportRepository {
  final AppDatabase database;
  final TransactionLocalDataSource localDataSource;
  final SyncDao outbox;
  final Future<void> Function()? onQueued;

  static const _uuid = Uuid();

  TransactionImportRepositoryImpl({
    required this.database,
    required this.localDataSource,
    required this.outbox,
    this.onQueued,
  });

  @override
  Future<List<String>> importAll(List<CreateTransactionRequest> requests) async {
    final createdAt = DateTime.now();
    final entries = [for (final request in requests) (_uuid.v4(), request)];

    await database.transaction(() async {
      for (final (id, request) in entries) {
        await localDataSource.saveTransaction(
          Transaction(
            id: id,
            walletId: request.walletId,
            categoryId: request.categoryId,
            description: request.description,
            amount: request.amount,
            type: TransactionTypeExtension.fromValue(request.transactionType),
            transactionDate: request.transactionDate,
            note: request.note,
            counterparty: request.counterparty,
            dueDate: request.dueDate,
            excludeFromReport: request.excludeFromReport,
            eventId: request.eventId,
            createdAt: createdAt,
          ),
          isSynced: false,
        );
      }
      await outbox.queueNew('transaction', SyncActionType.create, {
        for (final (id, request) in entries) id: {...request.toJson(), 'id': id},
      });
    });
    _flush();
    return [for (final (id, _) in entries) id];
  }

  @override
  Future<void> undo(List<String> ids) async {
    await database.transaction(() async {
      for (final id in ids) {
        await localDataSource.deleteTransaction(id);
      }
      // Vẫn gửi lệnh xoá cả khi lệnh tạo chưa đi: lượt đồng bộ đang chạy có thể đã cầm nó.
      await outbox.queueNew(
          'transaction', SyncActionType.delete, {for (final id in ids) id: const {}});
    });
    _flush();
  }

  void _flush() => unawaited(Future.sync(() => onQueued?.call()).catchError((_) {}));
}

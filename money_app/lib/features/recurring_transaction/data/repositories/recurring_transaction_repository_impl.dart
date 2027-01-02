import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../../../core/sync/record_cache.dart';
import '../../../category/data/datasources/category_local_datasource.dart';
import '../../../wallet/data/datasources/wallet_local_datasource.dart';
import '../../domain/entities/recurring_transaction.dart';
import '../../domain/repositories/recurring_transaction_repository.dart';
import '../datasources/recurring_transaction_remote_datasource.dart';
import '../../domain/requests/create_recurring_transaction_request.dart';
import '../../domain/requests/update_recurring_transaction_request.dart';
import '../../../../core/locale/app_text.dart';

/// Máy chỉ giữ quy tắc. Sinh giao dịch từ quy tắc luôn là việc của server: để máy cùng
/// sinh thì mỗi kỳ có hai giao dịch.
class RecurringTransactionRepositoryImpl implements RecurringTransactionRepository {
  static const _type = 'recurring';

  final RecurringTransactionRemoteDataSource _remoteDataSource;
  final WalletLocalDataSource _wallets;
  final CategoryLocalDataSource _categories;
  final OfflineWriter _writer;
  final RecordCache _cache;

  RecurringTransactionRepositoryImpl(
    this._remoteDataSource,
    this._wallets,
    this._categories,
    this._writer,
    this._cache,
  );

  @override
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    await _writer.flush();

    try {
      final fetched = await _remoteDataSource.getRecurringTransactions();
      await _cache.replaceAll(_type, fetched.map((r) => r.toCacheJson()));
    } on AppException catch (e) {
      if (!e.isOffline) rethrow;
      if (await _cache.readKnown(_type) == null) rethrow;
    }

    return getLocalRecurringTransactions();
  }

  @override
  Future<List<RecurringTransaction>> getLocalRecurringTransactions() async =>
      await getSavedRecurringTransactions() ?? [];

  @override
  Future<List<RecurringTransaction>?> getSavedRecurringTransactions() async =>
      (await _cache.readKnown(_type))?.map(RecurringTransaction.fromJson).toList()
        ?..sort((a, b) => a.nextOccurrence.compareTo(b.nextOccurrence));

  @override
  Stream<List<RecurringTransaction>> watchActiveBills() => _cache.watch(_type).map((rows) => rows
      .map(RecurringTransaction.fromJson)
      .where((r) => r.isBill && r.isActive)
      .toList()
    ..sort((a, b) => a.nextOccurrence.compareTo(b.nextOccurrence)));

  @override
  Future<void> markBillPaid(String id, DateTime dueDate) async {
    final current = await _cache.find(_type, id);
    if (current == null) return;
    final paid = RecurringTransaction.fromJson(current).completeOccurrence(dueDate);

    // Còn thay đổi khác của hoá đơn đang chờ gửi thì không được đánh dấu là đã đồng bộ.
    await _writer.hasQueued(_type, id)
        ? await _cache.putUnsynced(_type, paid.toCacheJson())
        : await _cache.putSynced(_type, paid.toCacheJson());
  }

  @override
  Future<RecurringTransaction> getRecurringTransaction(String id) async {
    try {
      return await _remoteDataSource.getRecurringTransaction(id);
    } on AppException catch (e) {
      final cached = await _cache.find(_type, id);
      if (!e.isOffline || cached == null) rethrow;
      return RecurringTransaction.fromJson(cached);
    }
  }

  @override
  Future<RecurringTransaction> createRecurringTransaction(
      CreateRecurringTransactionRequest request) {
    final id = const Uuid().v4();
    final withId = request.withId(id);

    return _writer.write(
      entityType: _type,
      entityId: id,
      action: SyncActionType.create,
      payload: withId.toJson(),
      online: () => _remoteDataSource.createRecurringTransaction(withId),
      offline: () async {
        final wallet = (await _wallets.getWallets())
            .where((w) => request.walletId == null ? w.isDefault : w.id == request.walletId)
            .firstOrNull;
        if (wallet == null) {
          throw AppException(appText.recurringNeedsWallet);
        }
        final category = (await _categories.getCategories())
            .where((c) => c.id == request.categoryId)
            .firstOrNull;
        final frequency = RecurringFrequencyExtension.fromValue(request.frequency);

        return _saveLocally(RecurringTransaction(
          id: id,
          customerId: '',
          walletId: wallet.id,
          walletName: wallet.name,
          walletCurrency: wallet.currency,
          categoryId: request.categoryId,
          categoryName: category?.name,
          amount: request.amount,
          description: request.description,
          transactionType: request.transactionType,
          frequency: frequency,
          dayOfMonth:
              frequency.isMonthBased ? request.dayOfMonth ?? request.startDate.day : null,
          nextOccurrence: request.startDate,
          endDate: request.endDate,
          isBill: request.isBill,
          createdAt: DateTime.now(),
        ));
      },
    );
  }

  @override
  Future<RecurringTransaction> updateRecurringTransaction(
          String id, UpdateRecurringTransactionRequest request) =>
      _writer.write(
        entityType: _type,
        entityId: id,
        action: SyncActionType.update,
        payload: request.toJson(),
        online: () => _remoteDataSource.updateRecurringTransaction(id, request),
        offline: () async {
          final current = await _cache.find(_type, id);
          if (current == null) throw AppException(appText.recurringNotFound);
          var updated = RecurringTransaction.fromJson({...current, ...request.toJson()});
          if (request.dayOfMonth != null) updated = updated.alignedToDayOfMonth();
          final skipped = request.skipDueDate;
          return _saveLocally(skipped == null ? updated : updated.completeOccurrence(skipped));
        },
      );

  Future<RecurringTransaction> _saveLocally(RecurringTransaction rule) async {
    await _cache.putUnsynced(_type, rule.toCacheJson());
    return rule;
  }

  @override
  Future<void> deleteRecurringTransaction(String id) => _writer.write<void>(
        entityType: _type,
        entityId: id,
        action: SyncActionType.delete,
        online: () => _remoteDataSource.deleteRecurringTransaction(id),
        offline: () => _cache.markDeleted(_type, id),
      );
}

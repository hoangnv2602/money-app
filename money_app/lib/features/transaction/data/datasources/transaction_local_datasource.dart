import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/transaction.dart';
import '../../../../core/utils/money.dart';

abstract class TransactionLocalDataSource {
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<Transaction?> getTransaction(String id);
  /// [isSynced] false = bản ghi do người dùng tạo tại máy, chưa đẩy lên được.
  Future<void> saveTransaction(Transaction transaction, {bool isSynced = true});
  Future<void> saveTransactions(List<Transaction> transactions);
  Future<void> deleteTransaction(String id);
  Future<void> clearTransactions();
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final AppDatabase _database;

  TransactionLocalDataSourceImpl(this._database);

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final query = _database.select(_database.transactionsTable)
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.transactionDate)]);

    if (walletId != null) {
      query.where((tbl) => tbl.walletId.equals(walletId));
    }
    if (startDate != null) {
      query.where((tbl) => tbl.transactionDate.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query.where((tbl) => tbl.transactionDate.isSmallerOrEqualValue(endDate));
    }

    final rows = await query.get();
    return rows.map(_toTransaction).toList();
  }

  @override
  Future<Transaction?> getTransaction(String id) async {
    final row = await (_database.select(_database.transactionsTable)
          ..where((tbl) => tbl.transactionId.equals(id))
          ..limit(1))
        .getSingleOrNull();

    return row == null ? null : _toTransaction(row);
  }

  @override
  Future<void> saveTransaction(Transaction transaction, {bool isSynced = true}) async {
    final companion = _toCompanion(transaction, isSynced: isSynced);

    await _database.into(_database.transactionsTable).insert(
          companion,
          onConflict: DoUpdate(
            (_) => companion,
            target: [_database.transactionsTable.transactionId],
          ),
        );
  }

  @override
  Future<void> saveTransactions(List<Transaction> transactions) async {
    for (final transaction in transactions) {
      await saveTransaction(transaction);
    }
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await (_database.delete(_database.transactionsTable)
          ..where((tbl) => tbl.transactionId.equals(id)))
        .go();
  }

  @override
  Future<void> clearTransactions() async {
    await _database.delete(_database.transactionsTable).go();
  }

  Transaction _toTransaction(TransactionsTableData row) {
    return Transaction(
      id: row.transactionId,
      walletId: row.walletId,
      categoryId: row.categoryId,
      description: row.description,
      amount: Money.fromStorage(row.amount),
      type: TransactionTypeExtension.fromValue(row.transactionType),
      transactionDate: row.transactionDate,
      note: row.note,
      transferGroupId: row.transferGroupId,
      counterWalletId: row.counterWalletId,
      isRecurring: row.isRecurring,
      createdAt: row.createdAt,
    );
  }

  TransactionsTableCompanion _toCompanion(Transaction transaction, {bool isSynced = true}) {
    return TransactionsTableCompanion.insert(
      transactionId: transaction.id,
      walletId: transaction.walletId,
      categoryId: Value(transaction.categoryId),
      description: transaction.description,
      amount: Money.toStorage(transaction.amount),
      transactionType: transaction.type.value,
      transactionDate: transaction.transactionDate,
      note: Value(transaction.note),
      transferGroupId: Value(transaction.transferGroupId),
      counterWalletId: Value(transaction.counterWalletId),
      isRecurring: Value(transaction.isRecurring),
      createdAt: Value(transaction.createdAt),
      isSynced: Value(isSynced),
    );
  }
}

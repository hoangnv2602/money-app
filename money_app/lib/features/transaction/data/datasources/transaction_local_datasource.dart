import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/category_look.dart';
import '../../domain/entities/transaction.dart';
import '../../../../core/utils/map_in_chunks.dart';
import '../../../../core/utils/money.dart';

abstract class TransactionLocalDataSource {
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  });
  Future<Transaction?> getTransaction(String id);
  /// [isSynced] false = bản ghi do người dùng tạo tại máy, chưa đẩy lên được.
  Future<void> saveTransaction(Transaction transaction, {bool isSynced = true});
  Future<void> saveTransactions(List<Transaction> transactions, {bool isSynced = true});

  /// Xoá một vế chuyển tiền là xoá cả cặp, như server: giữ lại một vế thì ví bên kia sai số dư.
  Future<void> deleteTransaction(String id);
  Future<void> clearTransactions();
}

typedef _Names = ({
  Map<String, WalletsTableData> wallets,
  Map<String, CategoriesTableData> categories,
  Set<String> groupWallets,
});

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final AppDatabase _database;

  TransactionLocalDataSourceImpl(this._database);

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final query = _database.select(_database.transactionsTable)
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.transactionDate)]);

    if (walletId != null) {
      query.where((tbl) => tbl.walletId.equals(walletId));
    } else {
      // Xem gộp chỉ gồm ví của mình, khớp với phần tổng: tiền trong ví người khác chia sẻ
      // không phải thu chi của mình. Xem riêng ví đó thì vẫn thấy đủ.
      final wallets = _database.walletsTable;
      final shared = _database.selectOnly(wallets)
        ..addColumns([wallets.walletId])
        ..where(wallets.sharePermission.isNotNull());
      query.where((tbl) => tbl.walletId.isNotInQuery(shared));
    }
    if (startDate != null) {
      query.where((tbl) => tbl.transactionDate.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      query.where((tbl) => tbl.transactionDate.isSmallerOrEqualValue(endDate));
    }

    if (limit != null) query.limit(limit);

    // `query.get()` dựng mọi bản ghi một hơi; lấy dòng thô về rồi dựng dần thì màn hình không đứng.
    final context = query.constructQuery();
    final rows = await _database
        .customSelect(
          context.sql,
          variables: context.introducedVariables,
          readsFrom: {_database.transactionsTable, _database.walletsTable},
        )
        .get();
    final names = await _loadNames();
    return mapInChunks(
      rows,
      (row) => _toTransaction(_database.transactionsTable.map(row.data), names),
    );
  }

  @override
  Future<Transaction?> getTransaction(String id) async {
    final row = await (_database.select(_database.transactionsTable)
          ..where((tbl) => tbl.transactionId.equals(id))
          ..limit(1))
        .getSingleOrNull();

    return row == null ? null : _toTransaction(row, await _loadNames());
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
  Future<void> saveTransactions(List<Transaction> transactions, {bool isSynced = true}) =>
      _database.transaction(() async {
        for (final transaction in transactions) {
          await saveTransaction(transaction, isSynced: isSynced);
        }
      });

  @override
  Future<void> deleteTransaction(String id) async {
    final group = (await getTransaction(id))?.transferGroupId;
    await (_database.delete(_database.photosTable)..where((p) => p.transactionId.equals(id))).go();
    await (_database.delete(_database.transactionsTable)
          ..where((tbl) => group == null
              ? tbl.transactionId.equals(id)
              : tbl.transferGroupId.equals(group)))
        .go();
  }

  @override
  Future<void> clearTransactions() async {
    await _database.delete(_database.transactionsTable).go();
  }

  /// Bảng giao dịch chỉ lưu id của ví và danh mục, nên phải tra tên, icon, màu lúc đọc.
  /// Chép sẵn vào từng dòng thì đổi tên danh mục xong, giao dịch cũ vẫn hiện tên cũ.
  ///
  /// Lấy cả danh mục đã xoá: giao dịch cũ vẫn trỏ tới nó.
  Future<_Names> _loadNames() async {
    final wallets = await _database.select(_database.walletsTable).get();
    final categories = await _database.select(_database.categoriesTable).get();

    // Chủ ví không có cờ nào báo ví đã chia sẻ cho ai, nên nhìn vào khoản người khác đã ghi.
    final tx = _database.transactionsTable;
    final recorded = await (_database.selectOnly(tx, distinct: true)
          ..addColumns([tx.walletId])
          ..where(tx.createdByName.isNotNull()))
        .get();

    return (
      groupWallets: {
        for (final row in recorded) row.read(tx.walletId)!,
        for (final w in wallets)
          if (w.sharePermission != null) w.walletId,
      },
      wallets: {for (final w in wallets) w.walletId: w},
      categories: {for (final c in categories) c.categoryId: c},
    );
  }

  Transaction _toTransaction(TransactionsTableData row, _Names names) {
    final category = names.categories[row.categoryId];
    final wallet = names.wallets[row.walletId];
    final permission = wallet?.sharePermission;

    final look = category == null ? null : CategoryLook.of(category.name, category.icon, category.color);

    return Transaction(
      id: row.transactionId,
      walletId: row.walletId,
      walletName: wallet?.name,
      categoryId: row.categoryId,
      categoryName: category?.name,
      categoryIcon: look?.$1,
      categoryColor: look?.$2,
      description: row.description,
      amount: Money.fromStorage(row.amount),
      type: TransactionTypeExtension.fromValue(row.transactionType),
      transactionDate: row.transactionDate,
      note: row.note,
      counterparty: row.counterparty,
      dueDate: row.dueDate,
      transferGroupId: row.transferGroupId,
      counterWalletId: row.counterWalletId,
      counterWalletName: names.wallets[row.counterWalletId]?.name,
      createdByName: row.createdByName,
      hasOtherRecorders: names.groupWallets.contains(row.walletId),
      excludeFromReport: row.excludeFromReport,
      eventId: row.eventId,
      canEdit: permission == null || (permission == 2 && row.createdByName == null),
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
      counterparty: Value(transaction.counterparty),
      dueDate: Value(transaction.dueDate),
      transferGroupId: Value(transaction.transferGroupId),
      counterWalletId: Value(transaction.counterWalletId),
      createdByName: Value(transaction.createdByName),
      excludeFromReport: Value(transaction.excludeFromReport),
      eventId: Value(transaction.eventId),
      isRecurring: Value(transaction.isRecurring),
      createdAt: Value(transaction.createdAt),
      isSynced: Value(isSynced),
    );
  }
}

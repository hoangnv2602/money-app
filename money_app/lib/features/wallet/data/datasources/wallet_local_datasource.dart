import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/wallet.dart';
import '../../../../core/utils/money.dart';

abstract class WalletLocalDataSource {
  Future<List<Wallet>> getWallets({String? customerId});
  Future<Wallet?> getWallet(String id);
  /// [isSynced] false = ví do người dùng tạo tại máy, chưa đẩy lên được.
  Future<void> saveWallet(Wallet wallet, {bool isSynced = true});
  Future<void> saveWallets(List<Wallet> wallets);
  Future<void> deleteWallet(String id);
  Future<void> clearWallets();
}

class WalletLocalDataSourceImpl implements WalletLocalDataSource {
  final AppDatabase _database;

  WalletLocalDataSourceImpl(this._database);

  @override
  Future<List<Wallet>> getWallets({String? customerId}) async {
    final query = _database.select(_database.walletsTable)
      ..orderBy([
        (tbl) => OrderingTerm.asc(tbl.sortOrder, nulls: NullsOrder.last),
        (tbl) => OrderingTerm.desc(tbl.createdAt),
      ]);

    if (customerId != null) {
      query.where((tbl) => tbl.customerId.equals(customerId));
    }

    final rows = await query.get();
    return rows.map(_toWallet).toList();
  }

  @override
  Future<Wallet?> getWallet(String id) async {
    final row =
        await (_database.select(_database.walletsTable)
              ..where((tbl) => tbl.walletId.equals(id))
              ..limit(1))
            .getSingleOrNull();

    return row == null ? null : _toWallet(row);
  }

  @override
  Future<void> saveWallet(Wallet wallet, {bool isSynced = true}) async {
    await _database
        .into(_database.walletsTable)
        .insert(
          _toCompanion(wallet, isSynced: isSynced),
          onConflict: DoUpdate(
            (_) => _toCompanion(wallet, isSynced: isSynced),
            target: [_database.walletsTable.walletId],
          ),
        );
  }

  @override
  Future<void> saveWallets(List<Wallet> wallets) async {
    for (final wallet in wallets) {
      await saveWallet(wallet);
    }
  }

  @override
  Future<void> deleteWallet(String id) async {
    await (_database.delete(
      _database.walletsTable,
    )..where((tbl) => tbl.walletId.equals(id))).go();
  }

  @override
  Future<void> clearWallets() async {
    await _database.delete(_database.walletsTable).go();
  }

  Wallet _toWallet(WalletsTableData row) {
    return Wallet(
      id: row.walletId,
      customerId: row.customerId ?? '',
      name: row.name,
      // Số dư để 0: nó không được lưu mà do repository tính từ giao dịch trong máy.
      balance: 0,
      initialBalance: Money.fromStorage(row.initialBalance),
      currency: row.currency,
      color: row.color ?? '#2563EB',
      icon: row.icon,
      walletType: row.walletType,
      bankName: row.bankName,
      note: row.note,
      isDefault: row.isDefault,
      isActive: row.isActive,
      excludeFromTotal: row.excludeFromTotal,
      createdAt: row.createdAt,
      targetAmount: row.targetAmount == null ? null : Money.fromStorage(row.targetAmount!),
      targetDate: row.targetDate,
      sharePermission: row.sharePermission,
      ownerName: row.ownerName,
      creditLimit: row.creditLimit == null ? null : Money.fromStorage(row.creditLimit!),
      statementDay: row.statementDay,
      paymentDueDay: row.paymentDueDay,
      sortOrder: row.sortOrder,
      hiddenCategoryIds:
          row.hiddenCategoryIds.isEmpty ? const [] : row.hiddenCategoryIds.split(','),
    );
  }

  WalletsTableCompanion _toCompanion(Wallet wallet, {bool isSynced = true}) {
    return WalletsTableCompanion.insert(
      walletId: wallet.id,
      customerId: Value(wallet.customerId),
      name: wallet.name,
      initialBalance: Value(Money.toStorage(wallet.initialBalance)),
      currency: Value(wallet.currency),
      color: Value(wallet.color),
      icon: Value(wallet.icon),
      walletType: Value(wallet.walletType),
      bankName: Value(wallet.bankName),
      note: Value(wallet.note),
      isDefault: Value(wallet.isDefault),
      isActive: Value(wallet.isActive),
      excludeFromTotal: Value(wallet.excludeFromTotal),
      // createdAt có thể chưa có (API không bắt buộc trả); để Drift dùng mặc định.
      createdAt: wallet.createdAt == null
          ? const Value.absent()
          : Value(wallet.createdAt!),
      targetAmount: Value(
        wallet.targetAmount == null ? null : Money.toStorage(wallet.targetAmount!),
      ),
      targetDate: Value(wallet.targetDate),
      sharePermission: Value(wallet.sharePermission),
      ownerName: Value(wallet.ownerName),
      creditLimit: Value(
        wallet.creditLimit == null ? null : Money.toStorage(wallet.creditLimit!),
      ),
      statementDay: Value(wallet.statementDay),
      paymentDueDay: Value(wallet.paymentDueDay),
      sortOrder: Value(wallet.sortOrder),
      hiddenCategoryIds: Value(wallet.hiddenCategoryIds.join(',')),
      isSynced: Value(isSynced),
    );
  }
}

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/wallet.dart';

abstract class WalletLocalDataSource {
  Future<List<Wallet>> getWallets({String? customerId});
  Future<Wallet?> getWallet(String id);
  Future<void> saveWallet(Wallet wallet);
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
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]);

    if (customerId != null) {
      query.where((tbl) => tbl.customerId.equals(customerId));
    }

    final rows = await query.get();
    return rows.map(_toWallet).toList();
  }

  @override
  Future<Wallet?> getWallet(String id) async {
    final row = await (_database.select(_database.walletsTable)
          ..where((tbl) => tbl.walletId.equals(id))
          ..limit(1))
        .getSingleOrNull();

    return row == null ? null : _toWallet(row);
  }

  @override
  Future<void> saveWallet(Wallet wallet) async {
    await _database.into(_database.walletsTable).insert(
          _toCompanion(wallet),
          onConflict: DoUpdate(
            (_) => _toCompanion(wallet),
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
    await (_database.delete(_database.walletsTable)
          ..where((tbl) => tbl.walletId.equals(id)))
        .go();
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
      balance: row.balance,
      currency: row.currency,
      color: row.color ?? '#2563EB',
      walletType: row.walletType,
      bankName: row.bankName,
      goalAmount: row.goalAmount,
      endDate: row.endDate,
      isDefault: row.isDefault,
      isActive: row.isActive,
      excludeFromTotal: row.excludeFromTotal,
      createdAt: row.createdAt,
    );
  }

  WalletsTableCompanion _toCompanion(Wallet wallet) {
    return WalletsTableCompanion.insert(
      walletId: wallet.id,
      customerId: Value(wallet.customerId),
      name: wallet.name,
      balance: Value(wallet.balance),
      currency: Value(wallet.currency),
      color: Value(wallet.color),
      walletType: Value(wallet.walletType),
      bankName: Value(wallet.bankName),
      goalAmount: Value(wallet.goalAmount),
      endDate: Value(wallet.endDate),
      isDefault: Value(wallet.isDefault),
      isActive: Value(wallet.isActive),
      excludeFromTotal: Value(wallet.excludeFromTotal),
      createdAt: Value(wallet.createdAt),
    );
  }
}

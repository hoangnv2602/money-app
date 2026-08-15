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
    String? where;
    List<Object?>? whereArgs;

    if (customerId != null) {
      where = 'customer_id = ?';
      whereArgs = [customerId];
    }

    final results = await AppDatabase.query(
      'wallets',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );

    return results.map((map) => _mapToWallet(map)).toList();
  }

  @override
  Future<Wallet?> getWallet(String id) async {
    final results = await AppDatabase.query(
      'wallets',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return _mapToWallet(results.first);
  }

  @override
  Future<void> saveWallet(Wallet wallet) async {
    await AppDatabase.insert('wallets', _walletToMap(wallet));
  }

  @override
  Future<void> saveWallets(List<Wallet> wallets) async {
    for (final wallet in wallets) {
      await saveWallet(wallet);
    }
  }

  @override
  Future<void> deleteWallet(String id) async {
    await AppDatabase.delete(
      'wallets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clearWallets() async {
    await AppDatabase.clearTable('wallets');
  }

  Wallet _mapToWallet(Map<String, dynamic> map) {
    return Wallet.fromJson({
      'id': map['id'],
      'customerId': map['customer_id'],
      'name': map['name'],
      'balance': map['balance'],
      'currency': map['currency'],
      'color': map['color'],
      'walletType': map['wallet_type'],
      'bankName': map['bank_name'],
      'goalAmount': map['goal_amount'],
      'endDate': map['end_date'],
      'isDefault': map['is_default'] == 1,
      'isActive': map['is_active'] == 1,
      'excludeFromTotal': map['exclude_from_total'] == 1,
      'createdAt': map['created_at'],
    });
  }

  Map<String, dynamic> _walletToMap(Wallet wallet) {
    return {
      'id': wallet.id,
      'customer_id': wallet.customerId,
      'name': wallet.name,
      'balance': wallet.balance,
      'currency': wallet.currency,
      'color': wallet.color,
      'wallet_type': wallet.walletType,
      'bank_name': wallet.bankName,
      'goal_amount': wallet.goalAmount,
      'end_date': wallet.endDate?.toIso8601String(),
      'is_default': wallet.isDefault ? 1 : 0,
      'is_active': wallet.isActive ? 1 : 0,
      'exclude_from_total': wallet.excludeFromTotal ? 1 : 0,
      'created_at': wallet.createdAt.toIso8601String(),
    };
  }
}
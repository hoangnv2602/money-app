import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';
import '../../../wallet/data/datasources/wallet_local_datasource.dart';

/// Wallet repository with offline-first approach
class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  final WalletLocalDataSource localDataSource;

  WalletRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Wallet>> getWallets({String? customerId}) async {
    try {
      final wallets = await remoteDataSource.getWallets(customerId: customerId);
      await localDataSource.saveWallets(wallets);
      return wallets;
    } catch (e) {
      return localDataSource.getWallets(customerId: customerId);
    }
  }

  @override
  Future<Wallet> createWallet(Map<String, dynamic> data) async {
    final result = await remoteDataSource.createWallet(
      name: data['name'] as String,
      currency: data['currency'] as String,
      walletType: data['walletType'] as int,
      bankName: data['bankName'] as String?,
      goalAmount: data['goalAmount'] as double?,
      endDate: data['endDate'] as DateTime?,
      initialBalance: data['initialBalance'] as double? ?? 0,
      color: data['color'] as String? ?? '#2563EB',
      isDefault: data['isDefault'] as bool? ?? false,
      excludeFromTotal: data['excludeFromTotal'] as bool? ?? false,
      customerId: data['customerId'] as String? ?? '1',
    );
    await localDataSource.saveWallet(result);
    return result;
  }

  @override
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data) async {
    return remoteDataSource.updateWallet(id, data);
  }

  @override
  Future<void> deleteWallet(String id) async {
    await remoteDataSource.deleteWallet(id);
    await localDataSource.deleteWallet(id);
  }
}
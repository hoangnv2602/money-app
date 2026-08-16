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
      // Server tự lọc theo chủ token; customerId chỉ dùng cho cache cục bộ.
      final wallets = await remoteDataSource.getWallets();
      await localDataSource.saveWallets(wallets);
      return wallets;
    } catch (e) {
      // Offline thì dùng cache. Nhưng cache rỗng mà vẫn nuốt lỗi thì màn hình hiện
      // "Chưa có ví nào" — sai sự thật và giấu luôn lỗi (đây chính là cách một lỗi
      // parse JSON từng bị che mất). Không có gì để hiện thì ném ra cho UI báo lỗi.
      final cached = await localDataSource.getWallets(customerId: customerId);
      if (cached.isEmpty) rethrow;

      return cached;
    }
  }

  @override
  Future<Wallet> createWallet(Map<String, dynamic> data) async {
    final result = await remoteDataSource.createWallet(
      name: data['name'] as String,
      currency: data['currency'] as String,
      walletType: data['walletType'] as int,
      bankName: data['bankName'] as String?,
      initialBalance: data['initialBalance'] as double? ?? 0,
      color: data['color'] as String? ?? '#2563EB',
      isDefault: data['isDefault'] as bool? ?? false,
      excludeFromTotal: data['excludeFromTotal'] as bool? ?? false,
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
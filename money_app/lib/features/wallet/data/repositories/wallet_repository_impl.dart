import 'dart:async';

import '../../../../core/finance/finance_service.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';
import '../../../wallet/data/datasources/wallet_local_datasource.dart';

/// Đọc từ máy trước, gọi mạng sau.
class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  final WalletLocalDataSource localDataSource;
  final FinanceService financeService;

  WalletRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.financeService,
  });

  @override
  Future<List<Wallet>> getWallets({
    String? customerId,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) await _refresh();

    final cached = await localDataSource.getWallets(customerId: customerId);

    if (cached.isNotEmpty) {
      if (!forceRefresh) unawaited(_refreshQuietly());
      return _withComputedBalance(cached);
    }

    // Chưa có gì trong máy thì phải chờ mạng. Mạng cũng hỏng thì để lỗi nổi lên: nuốt
    // đi là màn hình hiện "Chưa có ví nào" — sai sự thật, và giấu luôn lỗi thật (đây
    // chính là cách một lỗi parse JSON từng bị che mất).
    await _refresh();
    return _withComputedBalance(
      await localDataSource.getWallets(customerId: customerId),
    );
  }

  /// Số dư là số **tính ra** từ số dư ban đầu cộng giao dịch trong máy, không phải con
  /// số server gửi kèm. Lấy số của server thì ngay khi người dùng ghi một giao dịch lúc
  /// không có mạng, số dư đứng im và lệch với chính danh sách giao dịch ngay bên dưới.
  Future<List<Wallet>> _withComputedBalance(List<Wallet> wallets) async {
    if (wallets.isEmpty) return wallets;

    final balances = await financeService.allWalletBalances();

    return [
      for (final wallet in wallets)
        wallet.copyWith(balance: balances[wallet.id] ?? wallet.balance),
    ];
  }

  Future<void> _refresh() async {
    // Server tự lọc theo chủ token; customerId chỉ dùng cho cache cục bộ.
    final wallets = await remoteDataSource.getWallets();
    await localDataSource.saveWallets(wallets);
  }

  Future<void> _refreshQuietly() async {
    try {
      await _refresh();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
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

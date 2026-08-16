import '../entities/wallet.dart';

abstract class WalletRepository {
  /// [forceRefresh] để chờ mạng thay vì trả ngay dữ liệu trong máy.
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false});
  Future<Wallet> createWallet(Map<String, dynamic> data);
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data);
  Future<void> deleteWallet(String id);
}
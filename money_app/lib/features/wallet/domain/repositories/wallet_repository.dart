import '../entities/wallet.dart';

abstract class WalletRepository {
  Future<List<Wallet>> getWallets({String? customerId});
  Future<Wallet> createWallet(Map<String, dynamic> data);
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data);
  Future<void> deleteWallet(String id);
}
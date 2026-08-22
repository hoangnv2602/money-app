import '../entities/wallet.dart';
import '../requests/create_wallet_request.dart';
import '../requests/update_wallet_request.dart';

abstract class WalletRepository {
  /// [forceRefresh] để chờ mạng thay vì trả ngay dữ liệu trong máy.
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false});
  Future<Wallet> createWallet(CreateWalletRequest request);
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request);
  Future<void> deleteWallet(String id);
}

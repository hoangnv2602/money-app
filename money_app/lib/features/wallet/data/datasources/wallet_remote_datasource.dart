import '../../../../core/network/api_service.dart';
import '../../domain/entities/wallet.dart';

/// Abstract interface for wallet remote data source
abstract class WalletRemoteDataSource {
  /// Ví của người đang đăng nhập. Không nhận customerId: server lấy chủ sở hữu từ token.
  Future<List<Wallet>> getWallets();
  Future<Wallet> getWallet(String id);
  Future<Wallet> createWallet({
    required String name,
    required String currency,
    required int walletType,
    String? bankName,
    double initialBalance = 0,
    String color = '#2563EB',
    bool isDefault = false,
    bool excludeFromTotal = false,
  });
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data);
  Future<void> deleteWallet(String id);
}

/// Implementation using ApiService
class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  final ApiService _apiService;

  WalletRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Wallet>> getWallets() async {
    // GET /wallets = ví của chính mình. Trước đây gọi /wallets/customer/1 với id giả,
    // API đòi Guid nên luôn trả 400.
    final response = await _apiService.get('/wallets');
    final list = response.data as List<dynamic>;
    return list
        .map((json) => Wallet.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Wallet> getWallet(String id) async {
    final response = await _apiService.get('/wallets/$id');
    return Wallet.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Wallet> createWallet({
    required String name,
    required String currency,
    required int walletType,
    String? bankName,
    double initialBalance = 0,
    String color = '#2563EB',
    bool isDefault = false,
    bool excludeFromTotal = false,
  }) async {
    // Không gửi customerId: server gán ví cho chủ của token.
    final response = await _apiService.post(
      '/wallets',
      data: {
        'name': name,
        'currency': currency,
        'color': color,
        'walletType': walletType,
        'bankName': bankName,
        'initialBalance': initialBalance,
        'isDefault': isDefault,
        'excludeFromTotal': excludeFromTotal,
      },
    );
    return Wallet.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data) async {
    final response = await _apiService.put('/wallets/$id', data: data);
    return Wallet.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteWallet(String id) async {
    await _apiService.delete('/wallets/$id');
  }
}
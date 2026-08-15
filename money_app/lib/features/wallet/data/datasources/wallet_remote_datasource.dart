import '../../../../core/network/api_service.dart';
import '../../domain/entities/wallet.dart';

/// Abstract interface for wallet remote data source
abstract class WalletRemoteDataSource {
  Future<List<Wallet>> getWallets({String? customerId});
  Future<Wallet> getWallet(String id);
  Future<Wallet> createWallet({
    required String name,
    required String currency,
    required int walletType,
    String? bankName,
    double? goalAmount,
    DateTime? endDate,
    double initialBalance = 0,
    String color = '#2563EB',
    bool isDefault = false,
    bool excludeFromTotal = false,
    String customerId = '1',
  });
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data);
  Future<void> deleteWallet(String id);
}

/// Implementation using ApiService
class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  final ApiService _apiService;

  WalletRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Wallet>> getWallets({String? customerId}) async {
    final response = await _apiService.get(
      '/wallets/customer/${customerId ?? '1'}',
    );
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
    double? goalAmount,
    DateTime? endDate,
    double initialBalance = 0,
    String color = '#2563EB',
    bool isDefault = false,
    bool excludeFromTotal = false,
    String customerId = '1',
  }) async {
    final response = await _apiService.post(
      '/wallets?customerId=$customerId',
      data: {
        'name': name,
        'currency': currency,
        'color': color,
        'walletType': walletType,
        'bankName': bankName,
        'goalAmount': goalAmount,
        'endDate': endDate?.toUtc().toIso8601String(),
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
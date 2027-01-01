import '../../../../core/network/api_service.dart';
import '../../domain/entities/bank_item.dart';
import '../../domain/entities/bank_link.dart';

abstract class BankLinkRemoteDataSource {
  Future<List<BankItem>> getTransactions();
  Future<void> markHandled(String id);
  Future<List<BankLink>> getLinks();
  Future<BankLink> connect(String walletId);
  Future<void> disconnect(String walletId);
}

class BankLinkRemoteDataSourceImpl implements BankLinkRemoteDataSource {
  final ApiService _api;

  BankLinkRemoteDataSourceImpl(this._api);

  @override
  Future<List<BankItem>> getTransactions() async {
    final response = await _api.get('/bank-links/transactions');
    return [
      for (final json in response.data as List<dynamic>)
        BankItem.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> markHandled(String id) => _api.post('/bank-links/transactions/$id/handled');

  @override
  Future<List<BankLink>> getLinks() async {
    final response = await _api.get('/bank-links');
    return [
      for (final json in response.data as List<dynamic>)
        BankLink.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<BankLink> connect(String walletId) async {
    final response = await _api.put('/bank-links/$walletId');
    return BankLink.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> disconnect(String walletId) => _api.delete('/bank-links/$walletId');
}

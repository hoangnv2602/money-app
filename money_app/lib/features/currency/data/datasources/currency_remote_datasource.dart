import '../../../../core/network/api_service.dart';
import '../../domain/entities/currency.dart';

abstract class CurrencyRemoteDataSource {
  Future<List<Currency>> getCurrencies();
}

class CurrencyRemoteDataSourceImpl implements CurrencyRemoteDataSource {
  final ApiService _apiService;

  CurrencyRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<Currency>> getCurrencies() async {
    final response = await _apiService.get('/currencies');
    final list = response.data as List<dynamic>;
    return list.map((e) => Currency.fromJson(e as Map<String, dynamic>)).toList();
  }
}

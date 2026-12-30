import '../../domain/entities/currency.dart';
import '../../domain/repositories/currency_repository.dart';
import '../datasources/currency_remote_datasource.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  final CurrencyRemoteDataSource _remoteDataSource;

  /// Danh sách này cố định trong code phía server, gần như không đổi trong một
  /// phiên dùng app — nhớ tạm để mở lại bảng chọn nhiều lần không gọi mạng lại.
  List<Currency>? _cache;

  CurrencyRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Currency>> getCurrencies() async {
    final cached = _cache;
    if (cached != null) return cached;

    final currencies = await _remoteDataSource.getCurrencies();
    _cache = currencies;
    return currencies;
  }
}

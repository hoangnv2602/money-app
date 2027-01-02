import 'dart:async';

import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/currency.dart';
import '../../domain/repositories/currency_repository.dart';
import '../datasources/currency_remote_datasource.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  static const _type = 'currency';

  final CurrencyRemoteDataSource _remoteDataSource;
  final RecordCache _cache;

  /// Danh sách này cố định trong code phía server, nên mỗi lần mở app chỉ cần hỏi một lần.
  bool _isFresh = false;

  CurrencyRepositoryImpl(this._remoteDataSource, this._cache);

  @override
  Future<List<Currency>> getCurrencies() async {
    final saved = await _cache.readKnown(_type);
    if (saved == null) return _download();

    if (!_isFresh) unawaited(_download().then<void>((_) {}, onError: (_) {}));
    return saved.map(Currency.fromJson).toList();
  }

  Future<List<Currency>> _download() async {
    final currencies = await _remoteDataSource.getCurrencies();
    await _cache.replaceAll(_type, currencies.map((c) => c.toJson()));
    _isFresh = true;
    return currencies;
  }
}

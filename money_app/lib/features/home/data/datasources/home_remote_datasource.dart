import '../../../../core/network/api_service.dart';
import '../../../../core/utils/device_currency.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../domain/entities/home_overview.dart';

abstract class HomeRemoteDataSource {
  /// Gọi song song hai endpoint rồi ghép lại thành số liệu màn hình tổng quan.
  Future<HomeOverview> getOverview({int? month, int? year});
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final ApiService _apiService;

  HomeRemoteDataSourceImpl(this._apiService);

  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async {
    final query = <String, dynamic>{};
    if (month != null) query['month'] = month;
    if (year != null) query['year'] = year;

    // Hai endpoint độc lập nhau nên gọi song song, không nối tiếp.
    final responses = await Future.wait([
      _apiService.get('/transactions/overview',
          queryParameters: query.isEmpty ? null : query),
      _apiService.get('/wallets/summary'),
    ]);

    final overview = responses[0].data as Map<String, dynamic>;
    final summary = responses[1].data as Map<String, dynamic>;

    final balances = (summary['totals'] as List<dynamic>? ?? [])
        .map((e) => CurrencyTotal.fromJson(e as Map<String, dynamic>))
        .toList();

    return HomeOverview(
      month: overview['month'] as int,
      year: overview['year'] as int,
      currency: balances.isEmpty ? DeviceCurrency.code : overview['currency'] as String,
      totalIncome: (overview['totalIncome'] as num?)?.toDouble() ?? 0,
      totalExpense: (overview['totalExpense'] as num?)?.toDouble() ?? 0,
      netAmount: (overview['netAmount'] as num?)?.toDouble() ?? 0,
      previousMonthExpense: (overview['previousMonthExpense'] as num?)?.toDouble() ?? 0,
      averageDailyExpense: (overview['averageDailyExpense'] as num?)?.toDouble() ?? 0,
      topSpending: (overview['topSpending'] as List<dynamic>? ?? [])
          .map((e) => CategorySpending.fromJson(e as Map<String, dynamic>))
          .toList(),
      recentTransactions: (overview['recentTransactions'] as List<dynamic>? ?? [])
          .map((e) => Transaction.fromJson(e as Map<String, dynamic>))
          .toList(),
      balances: balances,
      excludedWalletCount: summary['excludedWalletCount'] as int? ?? 0,
    );
  }
}

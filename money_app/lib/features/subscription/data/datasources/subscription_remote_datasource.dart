import '../../../../core/network/api_service.dart';
import '../../domain/entities/subscription.dart';

/// Abstract interface for subscription remote data source
abstract class SubscriptionRemoteDataSource {
  Future<Subscription> getSubscription();
  Future<Subscription> upgradeToPro();
  Future<void> cancelSubscription();
}

/// Implementation using ApiService
class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  final ApiService _apiService;

  SubscriptionRemoteDataSourceImpl(this._apiService);

  @override
  Future<Subscription> getSubscription() async {
    final response = await _apiService.get('/subscription');
    return Subscription.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Subscription> upgradeToPro() async {
    final response = await _apiService.post('/subscription/upgrade');
    return Subscription.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> cancelSubscription() async {
    await _apiService.delete('/subscription');
  }
}
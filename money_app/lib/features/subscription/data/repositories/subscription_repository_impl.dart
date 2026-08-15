import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_remote_datasource.dart';

/// Subscription repository implementation
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource _remoteDataSource;

  SubscriptionRepositoryImpl(this._remoteDataSource);

  @override
  Future<Subscription?> getSubscription() async {
    try {
      return await _remoteDataSource.getSubscription();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Subscription> upgradeToPro() async {
    return await _remoteDataSource.upgradeToPro();
  }

  @override
  Future<void> cancelSubscription() async {
    await _remoteDataSource.cancelSubscription();
  }
}
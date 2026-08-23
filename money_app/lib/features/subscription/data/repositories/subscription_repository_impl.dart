import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_categories.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_remote_datasource.dart';

/// Subscription repository implementation
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource _remoteDataSource;

  SubscriptionRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<SubscriptionPlanOption>> getPlans({
    String category = SubscriptionCategories.app,
  }) async {
    return _remoteDataSource.getPlans(category: category);
  }

  @override
  Future<Subscription?> getSubscription({
    String category = SubscriptionCategories.app,
  }) async {
    try {
      return await _remoteDataSource.getSubscription(category: category);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Subscription> subscribe(String planId) async {
    return await _remoteDataSource.subscribe(planId);
  }

  @override
  Future<void> cancelSubscription() async {
    await _remoteDataSource.cancelSubscription();
  }
}

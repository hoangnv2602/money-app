import '../../../../core/errors/app_exception.dart';
import '../../../../core/sync/record_cache.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_categories.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_remote_datasource.dart';

/// Subscription repository implementation
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionRemoteDataSource _remoteDataSource;

  final RecordCache _cache;

  SubscriptionRepositoryImpl(this._remoteDataSource, this._cache);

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
      final subscription = await _remoteDataSource.getSubscription(category: category);
      await _cache.replaceAll(_cacheKey(category), [?subscription?.toJson()]);
      return subscription;
    } catch (e) {
      if (!AppException.from(e).isOffline) return null;
      // Mất mạng mà trả null thì người đang trả tiền thấy mình là "Miễn phí".
      return getSavedSubscription(category: category);
    }
  }

  static String _cacheKey(String category) => 'subscription:$category';

  @override
  Future<Subscription?> getSavedSubscription({
    String category = SubscriptionCategories.app,
  }) async {
    final saved = (await _cache.read(_cacheKey(category))).map(Subscription.fromJson).firstOrNull;
    return saved != null && saved.isActive ? saved : null;
  }

  @override
  Future<void> cancelSubscription() async {
    await _remoteDataSource.cancelSubscription();
  }

  @override
  Future<Subscription?> registerGooglePlay(String purchaseToken) =>
      _remoteDataSource.registerGooglePlay(purchaseToken);
}

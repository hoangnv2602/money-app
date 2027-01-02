import '../../../../core/network/api_service.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_categories.dart';
import '../../domain/entities/subscription_plan.dart';

/// Abstract interface for subscription remote data source
abstract class SubscriptionRemoteDataSource {
  /// Các gói đang mở bán trong một loại gói.
  Future<List<SubscriptionPlanOption>> getPlans({String category = SubscriptionCategories.app});

  /// Gói đang dùng của người đang đăng nhập trong một loại gói; null khi chưa mua gói nào.
  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app});

  Future<void> cancelSubscription();

  /// Null khi lần mua chưa dùng được (204).
  Future<Subscription?> registerGooglePlay(String purchaseToken);
}

/// Implementation using ApiService
class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  final ApiService _apiService;

  SubscriptionRemoteDataSourceImpl(this._apiService);

  @override
  Future<List<SubscriptionPlanOption>> getPlans({
    String category = SubscriptionCategories.app,
  }) async {
    final response = await _apiService.get(
      '/subscriptions/plans/active',
      queryParameters: {'category': category},
    );
    final list = response.data as List<dynamic>;
    return list
        .map((json) => SubscriptionPlanOption.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Subscription?> getSubscription({
    String category = SubscriptionCategories.app,
  }) async {
    final response = await _apiService.get(
      '/subscriptions/me',
      queryParameters: {'category': category},
    );

    // 204: chưa đăng ký gói nào — là trạng thái bình thường, không phải lỗi.
    final data = response.data;
    if (data == null || data is! Map<String, dynamic>) return null;

    return Subscription.fromJson(data);
  }

  @override
  Future<void> cancelSubscription() async {
    await _apiService.delete('/subscriptions/me');
  }

  @override
  Future<Subscription?> registerGooglePlay(String purchaseToken) async {
    final response = await _apiService.post(
      '/subscriptions/google-play',
      data: {'purchaseToken': purchaseToken},
    );
    final data = response.data;
    return data is Map<String, dynamic> ? Subscription.fromJson(data) : null;
  }
}

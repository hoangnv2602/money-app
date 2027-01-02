import '../entities/subscription.dart';
import '../entities/subscription_categories.dart';
import '../entities/subscription_plan.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionPlanOption>> getPlans({String category = SubscriptionCategories.app});

  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app});

  /// Gói còn hạn lưu trong máy, không hỏi server.
  Future<Subscription?> getSavedSubscription({String category = SubscriptionCategories.app});
  Future<void> cancelSubscription();

  /// Gửi mã mua hàng cho server kiểm. Null là chưa dùng được, ví dụ còn chờ thanh toán.
  Future<Subscription?> registerGooglePlay(String purchaseToken);
}

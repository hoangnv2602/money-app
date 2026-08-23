import '../entities/subscription.dart';
import '../entities/subscription_categories.dart';
import '../entities/subscription_plan.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionPlanOption>> getPlans({String category = SubscriptionCategories.app});

  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app});
  Future<Subscription> subscribe(String planId);
  Future<void> cancelSubscription();
}

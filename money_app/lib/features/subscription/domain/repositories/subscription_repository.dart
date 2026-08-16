import '../entities/subscription.dart';
import '../entities/subscription_plan.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionPlanOption>> getPlans();

  Future<Subscription?> getSubscription();
  Future<Subscription> subscribe(String planId);
  Future<void> cancelSubscription();
}

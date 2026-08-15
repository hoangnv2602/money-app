import '../entities/subscription.dart';

abstract class SubscriptionRepository {
  Future<Subscription?> getSubscription();
  Future<Subscription> upgradeToPro();
  Future<void> cancelSubscription();
}

part of 'subscription_cubit.dart';

abstract class SubscriptionState extends Equatable {
  const SubscriptionState();

  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionLoaded extends SubscriptionState {
  final Subscription? subscription;

  /// Gói đang mở bán, để màn hình nâng cấp hiển thị cho người dùng chọn.
  final List<SubscriptionPlanOption> plans;

  const SubscriptionLoaded(this.subscription, {this.plans = const []});

  @override
  List<Object?> get props => [subscription, plans];
}

class SubscriptionError extends SubscriptionState {
  final String message;

  const SubscriptionError(this.message);

  @override
  List<Object?> get props => [message];
}

class SubscriptionUpgrading extends SubscriptionState {}

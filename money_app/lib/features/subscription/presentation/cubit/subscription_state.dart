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

  /// Gói Liên kết ngân hàng — chỉ có giá trị ở trang Nâng cấp gói chung (category App,
  /// điểm vào mặc định), để gộp hiển thị cùng gói App thay vì người dùng chỉ thấy được
  /// nó khi đi vòng qua màn thêm ví ngân hàng. Rỗng ở màn Liên kết ngân hàng riêng vì
  /// lúc đó BankLinking đã là [subscription]/[plans] chính, gộp lại sẽ trùng.
  final Subscription? bankLinkingSubscription;
  final List<SubscriptionPlanOption> bankLinkingPlans;

  const SubscriptionLoaded(
    this.subscription, {
    this.plans = const [],
    this.bankLinkingSubscription,
    this.bankLinkingPlans = const [],
  });

  @override
  List<Object?> get props => [subscription, plans, bankLinkingSubscription, bankLinkingPlans];
}

class SubscriptionError extends SubscriptionState {
  final String message;

  const SubscriptionError(this.message);

  @override
  List<Object?> get props => [message];
}

class SubscriptionUpgrading extends SubscriptionState {}

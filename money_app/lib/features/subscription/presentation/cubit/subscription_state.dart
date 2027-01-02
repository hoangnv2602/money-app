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

  /// Gói Liên kết ngân hàng đang có, chỉ ở trang Nâng cấp gói chung (category App). Màn
  /// nạp riêng BankLinking thì nó đã là [subscription], gộp lại sẽ trùng.
  final Subscription? bankLinkingSubscription;

  const SubscriptionLoaded(
    this.subscription, {
    this.plans = const [],
    this.bankLinkingSubscription,
  });

  /// Gói đang dùng, nếu đổi được sang gói năm ngay trong app. Gói trả bằng chuyển khoản hay quản trị mở thì không: cửa
  /// hàng không biết gói đó, mua thêm là có hai gói chồng nhau.
  SubscriptionPlanOption? get changeableFrom {
    if (!(subscription?.isFromGooglePlay ?? false)) return null;
    final current = plans.where((p) => p.id == subscription!.planId).firstOrNull;
    return current?.planType == 'Monthly' && current?.googlePlayProductId != null ? current : null;
  }

  List<SubscriptionPlanOption> get changeOptions => changeableFrom == null
      ? const []
      : plans.where((p) => p.planType == 'Yearly' && p.googlePlayProductId != null).toList();

  @override
  List<Object?> get props => [subscription, plans, bankLinkingSubscription];
}

class SubscriptionError extends SubscriptionState {
  final String message;

  const SubscriptionError(this.message);

  @override
  List<Object?> get props => [message];
}

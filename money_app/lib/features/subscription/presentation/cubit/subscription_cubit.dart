import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';

// State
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

// Cubit
class SubscriptionCubit extends Cubit<SubscriptionState> {
  final SubscriptionRepository _repository;

  SubscriptionCubit(this._repository) : super(SubscriptionInitial());

  Future<void> loadSubscription() async {
    emit(SubscriptionLoading());
    try {
      final subscription = await _repository.getSubscription();

      // Danh sách gói hỏng thì vẫn hiện được gói hiện tại, chỉ là không nâng cấp được.
      List<SubscriptionPlanOption> plans;
      try {
        plans = await _repository.getPlans();
      } catch (_) {
        plans = const [];
      }

      emit(SubscriptionLoaded(subscription, plans: plans));
    } catch (e) {
      emit(const SubscriptionLoaded(null));
    }
  }

  /// Đăng ký gói; planId lấy từ danh sách gói đang mở bán của API.
  Future<void> subscribe(String planId) async {
    emit(SubscriptionUpgrading());
    try {
      await _repository.subscribe(planId);
      await loadSubscription();
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }

  Future<void> cancelSubscription() async {
    try {
      await _repository.cancelSubscription();
      await loadSubscription();
    } catch (e) {
      emit(SubscriptionError(e.toString()));
    }
  }
}
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';

part 'subscription_state.dart';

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
      emit(SubscriptionError(AppException.from(e).message));
    }
  }

  Future<void> cancelSubscription() async {
    try {
      await _repository.cancelSubscription();
      await loadSubscription();
    } catch (e) {
      emit(SubscriptionError(AppException.from(e).message));
    }
  }
}

import 'package:equatable/equatable.dart';
import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_categories.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';

part 'subscription_state.dart';

class SubscriptionCubit extends SafeCubit<SubscriptionState> {
  final SubscriptionRepository _repository;
  String _category = SubscriptionCategories.app;

  SubscriptionCubit(this._repository) : super(SubscriptionInitial());

  Future<void> loadSubscription({String category = SubscriptionCategories.app}) async {
    _category = category;
    emit(SubscriptionLoading());
    try {
      final subscription = await _repository.getSubscription(category: category);

      // Danh sách gói hỏng thì vẫn hiện được gói hiện tại, chỉ là không nâng cấp được.
      List<SubscriptionPlanOption> plans;
      try {
        plans = await _repository.getPlans(category: category);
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
      await loadSubscription(category: _category);
    } catch (e) {
      emit(SubscriptionError(AppException.from(e).message));
    }
  }

  Future<void> cancelSubscription() async {
    try {
      await _repository.cancelSubscription();
      await loadSubscription(category: _category);
    } catch (e) {
      emit(SubscriptionError(AppException.from(e).message));
    }
  }
}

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

      Subscription? bankLinkingSubscription;
      var bankLinkingPlans = const <SubscriptionPlanOption>[];

      // Trang Nâng cấp gói chung (điểm vào mặc định, category App) gộp thêm gói Liên kết
      // ngân hàng — đây là gói độc lập nhưng người dùng cần thấy hết các gói có thể mua ở
      // một chỗ, không phải mò qua màn thêm ví ngân hàng mới biết gói đó tồn tại.
      if (category == SubscriptionCategories.app) {
        try {
          bankLinkingSubscription = await _repository.getSubscription(
              category: SubscriptionCategories.bankLinking);
        } catch (_) {
          bankLinkingSubscription = null;
        }
        try {
          bankLinkingPlans =
              await _repository.getPlans(category: SubscriptionCategories.bankLinking);
        } catch (_) {
          bankLinkingPlans = const [];
        }
      }

      emit(SubscriptionLoaded(
        subscription,
        plans: plans,
        bankLinkingSubscription: bankLinkingSubscription,
        bankLinkingPlans: bankLinkingPlans,
      ));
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

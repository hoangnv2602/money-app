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
    final isFirstLoad = state is! SubscriptionLoaded;
    emit(SubscriptionLoading());
    try {
      if (isFirstLoad) {
        // Chờ server thì huy hiệu ở Tài khoản hiện "Miễn phí" với người đang trả tiền.
        final saved = await _repository.getSavedSubscription(category: category);
        if (saved != null) emit(SubscriptionLoaded(saved));
      }
      final subscription = await _repository.getSubscription(category: category);

      // Danh sách gói hỏng thì vẫn hiện được gói hiện tại, chỉ là không nâng cấp được.
      List<SubscriptionPlanOption> plans;
      try {
        plans = await _repository.getPlans(category: category);
      } catch (_) {
        plans = const [];
      }

      Subscription? bankLinkingSubscription;

      // Trang Nâng cấp gói chung (điểm vào mặc định, category App) gộp thêm gói Liên kết
      // ngân hàng đang có. Chưa có thì không nhắc tới, vì tính năng đó chưa mở.
      if (category == SubscriptionCategories.app) {
        try {
          bankLinkingSubscription = await _repository.getSubscription(
              category: SubscriptionCategories.bankLinking);
        } catch (_) {
          bankLinkingSubscription = null;
        }
      }

      emit(SubscriptionLoaded(
        subscription,
        plans: plans,
        bankLinkingSubscription: bankLinkingSubscription,
      ));
    } catch (e) {
      emit(const SubscriptionLoaded(null));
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

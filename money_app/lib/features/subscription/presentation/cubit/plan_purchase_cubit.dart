import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/cubit/safe_cubit.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/locale/app_text.dart';
import '../../../../core/plan/plan_limits.dart';
import '../../../../core/utils/app_log.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/plan_store.dart';
import '../../domain/repositories/subscription_repository.dart';

part 'plan_purchase_state.dart';

/// Mua gói qua cửa hàng. Dùng chung một bản cho cả app: kết quả mua có thể tới khi màn gói đã đóng, hoặc ở lần mở
/// app sau nếu app bị tắt giữa chừng.
///
/// App không tự mở gói. Nó chỉ chuyển mã mua hàng cho server, server hỏi lại cửa hàng rồi mới mở.
class PlanPurchaseCubit extends SafeCubit<PlanPurchaseState> {
  final PlanStore _store;
  final SubscriptionRepository _subscriptions;
  final AuthRepository _auth;
  final PlanLimitsStore _limits;
  final SharedPreferences _prefs;

  /// Id gói đang đổi sang mà server chưa mở. Người đang đổi gói vẫn là Premium, không nhớ lại thì lần mở app sau không
  /// hỏi cửa hàng và khoản vừa trả bị bỏ quên.
  static const _changingKey = 'plan_changing_to';

  StreamSubscription<List<StoreReceipt>>? _sub;

  /// Các lượt xử lý nối đuôi nhau: cùng một lần mua có thể được báo hai lần sát nhau.
  Future<void> _work = Future.value();

  /// Lượt khôi phục chạy ngầm lúc mở app thì không được hiện thông báo.
  bool _silent = false;

  PlanPurchaseCubit(this._store, this._subscriptions, this._auth, this._limits, this._prefs)
      : super(const PlanPurchaseState());

  bool get isSupported => _store.isSupported;

  /// Gọi sau khi vào app. Người đang là gói miễn phí hay đổi gói dở thì hỏi cửa hàng xem có lần mua nào
  /// server chưa biết.
  Future<void> start() async {
    if (!isSupported) return;
    _sub ??= _store.receipts.listen(
      (receipts) => _work = _work.then((_) => _handle(receipts)),
      onError: (Object e) => _fail(appText.purchaseFailed, e),
    );
    if (_limits.current.maxWallets == null && !_prefs.containsKey(_changingKey)) return;

    _silent = true;
    try {
      await _store.restore();
    } catch (e) {
      _silent = false;
      AppLog.info('Chưa hỏi được gói đã mua ở cửa hàng: $e');
    }
  }

  Future<void> loadPrices(List<SubscriptionPlanOption> plans) async {
    final ids = plans.map((p) => p.googlePlayProductId).nonNulls.toSet();
    if (!isSupported || ids.isEmpty) return;
    try {
      emit(state.copyWith(prices: await _store.prices(ids)));
    } catch (e) {
      AppLog.info('Chưa hỏi được giá gói ở cửa hàng: $e');
    }
  }

  Future<void> buy(String productId) => _buy(productId);

  /// Đổi từ gói đang dùng sang gói khác.
  Future<void> change(SubscriptionPlanOption plan, {required SubscriptionPlanOption from}) =>
      _buy(plan.googlePlayProductId!, replacing: from.googlePlayProductId, changingTo: plan.id);

  Future<void> _buy(String productId, {String? replacing, String? changingTo}) async {
    if (state.isBusy) return;
    _silent = false;
    emit(state.copyWith(isBusy: true));
    try {
      // Gắn lần mua với tài khoản này, để người đăng nhập sau trên cùng máy không nhận nhầm.
      final user = await _auth.getCachedUser() ?? await _auth.getCurrentUser();
      if (user == null) throw StateError('Not signed in');
      if (changingTo != null) await _prefs.setString(_changingKey, changingTo);
      await _store.buy(productId, accountId: user.id, replacing: replacing);
    } on PlanNotOwnedException catch (e) {
      await _prefs.remove(_changingKey);
      _fail(appText.planOnOtherGoogleAccount, e);
    } catch (e) {
      await _prefs.remove(_changingKey);
      _fail(appText.purchaseFailed, e);
    }
  }

  Future<void> restore() async {
    if (state.isBusy) return;
    _silent = false;
    emit(state.copyWith(isBusy: true));
    try {
      await _store.restore();
    } catch (e) {
      _fail(appText.purchaseFailed, e);
    }
  }

  /// Người sau đăng nhập trên máy này không được thấy thông báo của người trước.
  void clear() => emit(const PlanPurchaseState());

  Future<void> _handle(List<StoreReceipt> receipts) async {
    final silent = _silent;
    _silent = false;

    String? message;
    var opened = false;
    var needsRestore = false;

    for (final receipt in receipts) {
      switch (receipt.status) {
        case StoreReceiptStatus.canceled:
          await _prefs.remove(_changingKey);
        case StoreReceiptStatus.failed:
          await _prefs.remove(_changingKey);
          message = appText.purchaseFailed;
        case StoreReceiptStatus.pending:
          message = appText.purchasePending;
        case StoreReceiptStatus.alreadyOwned:
          needsRestore = true;
        case StoreReceiptStatus.paid:
          try {
            final subscription = await _subscriptions.registerGooglePlay(receipt.token);
            if (subscription == null) {
              message = appText.purchasePending;
            } else {
              opened = true;
              // Cửa hàng có thể báo lại gói cũ trong lúc gói mới còn chờ thanh toán.
              if (subscription.planId == _prefs.getString(_changingKey)) await _prefs.remove(_changingKey);
              await _complete(receipt);
            }
          } catch (e) {
            // Không báo cửa hàng là đã giao: lần mở app sau sẽ hỏi lại và gửi lên lần nữa.
            final error = AppException.from(e);
            AppLog.error('Server chưa nhận lần mua: ${error.message}');
            message = error.isOffline ? appText.purchaseNotConfirmed : error.message;
          }
      }
    }

    if (needsRestore) {
      await _store.restore();
      return;
    }
    if (receipts.isEmpty) message = appText.noPurchaseToRestore;
    if (opened) await _limits.refresh();

    emit(PlanPurchaseState(
      prices: state.prices,
      openedCount: state.openedCount + (opened ? 1 : 0),
      message: silent || opened ? null : message,
    ));
  }

  /// Server cũng tự báo Google, nên hỏng ở đây không phải là lỗi của lần mua.
  Future<void> _complete(StoreReceipt receipt) async {
    try {
      await receipt.complete();
    } catch (e) {
      AppLog.info('Chưa báo được cho cửa hàng là đã giao gói: $e');
    }
  }

  void _fail(String message, Object error) {
    AppLog.error('Không mua được gói: $error');
    emit(PlanPurchaseState(prices: state.prices, openedCount: state.openedCount, message: message));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}

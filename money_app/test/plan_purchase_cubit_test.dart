import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/plan/plan_limits.dart';
import 'package:money_app/features/subscription/domain/entities/subscription.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_plan.dart';
import 'package:money_app/features/subscription/domain/plan_store.dart';
import 'package:money_app/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:money_app/features/subscription/presentation/cubit/plan_purchase_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_plan_store.dart';

class _Server implements SubscriptionRepository {
  final tokens = <String>[];
  Object? error;
  bool usable = true;
  String planId = 'p';

  @override
  Future<Subscription?> registerGooglePlay(String purchaseToken) async {
    tokens.add(purchaseToken);
    if (error case final error?) throw error;
    if (!usable) return null;
    return Subscription(
      id: 's',
      planId: planId,
      planName: 'Premium tháng',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      amount: 0,
      status: 'Active',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakePlanStore store;
  late _Server server;
  late FakeLimitsApi api;
  late PlanPurchaseCubit cubit;
  var completed = 0;

  Future<void> report(List<StoreReceipt> receipts) async {
    store.controller.add(receipts);
    await pumpEventQueue();
  }

  StoreReceipt paid([String token = 'ma-1']) =>
      StoreReceipt(StoreReceiptStatus.paid, token: token, complete: () async => completed++);

  Future<void> build({String? limits, String? changingTo}) async {
    SharedPreferences.setMockInitialValues({'plan_limits': ?limits, 'plan_changing_to': ?changingTo});
    completed = 0;
    store = FakePlanStore();
    server = _Server();
    api = FakeLimitsApi();
    cubit = PlanPurchaseCubit(
      store,
      server,
      FakeSignedInUser(),
      PlanLimitsStore(await SharedPreferences.getInstance(), api),
      await SharedPreferences.getInstance(),
    );
    await cubit.start();
  }

  setUp(build);
  tearDown(() => cubit.close());

  test('mua gói gắn với đúng tài khoản, server nhận xong mới báo cửa hàng', () async {
    await cubit.buy('premium_monthly');
    expect(store.bought, [('premium_monthly', 'khach-1')]);
    expect(cubit.state.isBusy, isTrue);

    await report([paid()]);

    expect(server.tokens, ['ma-1']);
    expect(completed, 1);
    expect(cubit.state.openedCount, 1);
    expect(cubit.state.isBusy, isFalse);
    expect(cubit.state.message, isNull);
    expect(api.calls, 1, reason: 'mở gói xong phải hỏi lại hạn mức');
  });

  test('server không nhận thì không báo đã giao, để lần sau còn gửi lại được', () async {
    server.error = const AppException('Gói của tài khoản khác');
    await cubit.buy('premium_monthly');
    await report([paid()]);

    expect(completed, 0);
    expect(cubit.state.openedCount, 0);
    expect(cubit.state.message, 'Gói của tài khoản khác');
  });

  test('trả tiền xong mà mất mạng thì nói gói sẽ tự mở', () async {
    server.error = const AppException('mất mạng', isOffline: true);
    await cubit.buy('premium_monthly');
    await report([paid()]);

    expect(completed, 0);
    expect(cubit.state.message, contains('tự mở'));
  });

  test('còn chờ thanh toán thì chưa mở gói', () async {
    server.usable = false;
    await cubit.buy('premium_monthly');
    await report([paid()]);

    expect(completed, 0);
    expect(cubit.state.openedCount, 0);
    expect(cubit.state.message, contains('chờ thanh toán'));
  });

  test('bấm huỷ thì thôi, không báo lỗi', () async {
    await cubit.buy('premium_monthly');
    await report([const StoreReceipt(StoreReceiptStatus.canceled)]);

    expect(cubit.state.isBusy, isFalse);
    expect(cubit.state.message, isNull);
  });

  test('đã có gói ở cửa hàng mà server chưa biết thì tự khôi phục', () async {
    await cubit.buy('premium_monthly');
    final before = store.restores;
    await report([const StoreReceipt(StoreReceiptStatus.alreadyOwned)]);
    expect(store.restores, before + 1);

    await report([paid()]);
    expect(cubit.state.openedCount, 1);
  });

  test('mở app thì hỏi lại lần mua dở, không có gì thì im lặng', () async {
    expect(store.restores, 1);
    await report([]);
    expect(cubit.state.message, isNull);
  });

  test('tự bấm khôi phục mà không có gói nào thì nói rõ', () async {
    await report([]);
    await cubit.restore();
    await report([]);
    expect(cubit.state.message, contains('Không tìm thấy'));
  });

  test('đang có Premium thì không hỏi cửa hàng lúc mở app', () async {
    await cubit.close();
    await build(limits: '{"maxWallets":null,"canCreateExpenseCategory":true}');
    expect(store.restores, 0);
  });

  group('đổi gói', () {
    const premium = '{"maxWallets":null,"canCreateExpenseCategory":true}';
    SubscriptionPlanOption plan(String id, String type) => SubscriptionPlanOption(
          id: id,
          name: id,
          planType: type,
          price: 1,
          durationDays: 30,
          googlePlayProductId: 'ma_$id',
        );
    Future<void> change() => cubit.change(plan('nam', 'Yearly'), from: plan('thang', 'Monthly'));
    Future<String?> remembered() async => (await SharedPreferences.getInstance()).getString('plan_changing_to');

    test('báo cửa hàng gói nào bị thay, mở xong thì thôi nhớ', () async {
      server.planId = 'nam';
      await change();
      expect(store.bought, [('ma_nam', 'khach-1')]);
      expect(store.replaced, ['ma_thang']);
      expect(await remembered(), 'nam');

      await report([paid()]);
      expect(cubit.state.openedCount, 1);
      expect(await remembered(), isNull);
    });

    test('không thấy gói cũ trong tài khoản Google thì nói rõ, không bán thêm', () async {
      store.buyError = PlanNotOwnedException();
      await change();
      expect(store.bought, isEmpty);
      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.message, contains('tài khoản Google đã mua gói'));
      expect(await remembered(), isNull);
    });

    test('bấm huỷ thì gói cũ giữ nguyên, lần sau không hỏi lại', () async {
      await change();
      await report([const StoreReceipt(StoreReceiptStatus.canceled)]);
      expect(cubit.state.message, isNull);
      expect(await remembered(), isNull);
    });

    test('trả tiền xong mà mất mạng thì lần mở app sau hỏi lại dù đang là Premium', () async {
      server.error = const AppException('mất mạng', isOffline: true);
      await change();
      await report([paid()]);
      expect(await remembered(), 'nam');

      await cubit.close();
      await build(limits: premium, changingTo: 'nam');
      expect(store.restores, 1);
    });

    test('cửa hàng báo lại gói cũ thì vẫn nhớ là đang đổi dở', () async {
      await cubit.close();
      await build(limits: premium, changingTo: 'nam');
      server.planId = 'thang';
      await report([paid('ma-cu')]);
      expect(await remembered(), 'nam');
    });
  });

  test('gói chưa có mã Google Play thì không có giá', () async {
    store.listed = {'premium_monthly': '49.000 ₫'};
    SubscriptionPlanOption plan(String? productId) => SubscriptionPlanOption(
          id: '$productId',
          name: '',
          planType: 'Monthly',
          price: 1,
          durationDays: 30,
          googlePlayProductId: productId,
        );
    await cubit.loadPrices([plan(null)]);
    expect(cubit.state.prices, isEmpty);
    await cubit.loadPrices([plan(null), plan('premium_monthly')]);
    expect(cubit.state.prices, {'premium_monthly': '49.000 ₫'});
  });
}

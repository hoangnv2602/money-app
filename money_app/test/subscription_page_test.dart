import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/plan/plan_limits.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:money_app/features/assistant/presentation/cubit/assistant_status_cubit.dart';
import 'package:money_app/features/subscription/domain/entities/subscription.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_categories.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_plan.dart';
import 'package:money_app/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:money_app/features/subscription/presentation/cubit/plan_purchase_cubit.dart';
import 'package:money_app/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:money_app/features/subscription/presentation/pages/subscription_page.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_plan_store.dart';

class _Assistant implements AssistantRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepository implements SubscriptionRepository {
  @override
  Future<Subscription?> getSavedSubscription({String category = SubscriptionCategories.app}) async =>
      null;

  Subscription? active;
  String? productId;

  @override
  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app}) async =>
      category == SubscriptionCategories.app ? active : null;

  @override
  Future<List<SubscriptionPlanOption>> getPlans({
    String category = SubscriptionCategories.app,
  }) async =>
      [
        SubscriptionPlanOption.fromJson({
          'id': category,
          'name': 'Gói $category',
          'planType': 'Monthly',
          'category': category,
          'price': 49000,
          'durationDays': 30,
          'googlePlayProductId': ?productId,
        }),
      ];

  @override
  Future<void> cancelSubscription() async {}

  @override
  Future<Subscription?> registerGooglePlay(String purchaseToken) async => null;
}

void main() {
  late _FakeRepository repository;
  late FakePlanStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repository = _FakeRepository();
    store = FakePlanStore();
    sl.registerSingleton<PlanPurchaseCubit>(PlanPurchaseCubit(
      store,
      repository,
      FakeSignedInUser(),
      PlanLimitsStore(prefs, FakeLimitsApi()),
    ));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(prefs));
    sl.registerSingleton<AssistantStatusCubit>(AssistantStatusCubit(_Assistant()));
    sl.registerFactory<SubscriptionCubit>(() => SubscriptionCubit(repository));
  });

  tearDown(() => sl.reset());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: SubscriptionPage(),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('gói nào cũng ghi sắp ra mắt, không hiện giá', (tester) async {
    await pump(tester);

    expect(find.text('Gói App'), findsOneWidget);
    expect(find.text('Gói BankLinking'), findsNothing);
    expect(find.text('Sắp ra mắt'), findsOneWidget);
    expect(find.textContaining('49'), findsNothing);
  });

  testWidgets('so sánh gói miễn phí với Premium, chưa bật AI thì không kể tới AI', (tester) async {
    await pump(tester);

    expect(find.text('∞'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2));
    expect(find.text('Liên kết ngân hàng'), findsOneWidget);
    expect(find.text('Quét hoá đơn và trợ lý AI'), findsNothing);
  });

  testWidgets('đang có gói thì vẫn thấy gói của mình', (tester) async {
    repository.active = Subscription(
      id: 's',
      planId: 'p',
      planName: 'Premium tháng',
      planCategory: SubscriptionCategories.app,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      amount: 49000,
      status: 'Active',
    );
    await pump(tester);

    expect(find.text('Premium tháng'), findsOneWidget);
    expect(find.text('Đang dùng'), findsOneWidget);
    expect(find.text('Sắp ra mắt'), findsNothing);
  });

  testWidgets('cửa hàng có giá thì hiện đúng giá đó và mua được', (tester) async {
    repository.productId = 'premium_monthly';
    store.listed = {'premium_monthly': r'$1.99'};
    await pump(tester);

    expect(find.text(r'$1.99 mỗi tháng'), findsOneWidget);
    expect(find.text('Sắp ra mắt'), findsNothing);
    await tester.scrollUntilVisible(find.textContaining('tự gia hạn'), 100);
    await tester.ensureVisible(find.text('Đăng ký'));
    await tester.pump();
    await tester.tap(find.text('Đăng ký'));
    await tester.pump();
    expect(store.bought, [('premium_monthly', 'khach-1')]);
  });

  testWidgets('iPhone và web chưa bán thì vẫn là sắp ra mắt', (tester) async {
    repository.productId = 'premium_monthly';
    store
      ..isSupported = false
      ..listed = {'premium_monthly': r'$1.99'};
    await pump(tester);

    expect(find.text('Sắp ra mắt'), findsOneWidget);
    expect(find.text('Đăng ký'), findsNothing);
  });

  testWidgets('gói mua qua Google Play có lối sang đó để huỷ', (tester) async {
    repository.active = Subscription(
      id: 's',
      planId: 'p',
      planName: 'Premium tháng',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      amount: 49000,
      paymentMethod: 'GooglePlay',
      status: 'Active',
    );
    await pump(tester);

    expect(find.text('Quản lý gói trong Google Play'), findsOneWidget);
  });
}

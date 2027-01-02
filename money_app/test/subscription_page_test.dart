import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:money_app/features/assistant/presentation/cubit/assistant_status_cubit.dart';
import 'package:money_app/features/subscription/domain/entities/subscription.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_categories.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_plan.dart';
import 'package:money_app/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:money_app/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:money_app/features/subscription/presentation/pages/subscription_page.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Assistant implements AssistantRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepository implements SubscriptionRepository {
  @override
  Future<Subscription?> getSavedSubscription({String category = SubscriptionCategories.app}) async =>
      null;

  Subscription? active;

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
        }),
      ];

  @override
  Future<void> cancelSubscription() async {}
}

void main() {
  late _FakeRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repository = _FakeRepository();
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
    expect(find.text('Tự nhận giao dịch từ ngân hàng'), findsOneWidget);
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
}

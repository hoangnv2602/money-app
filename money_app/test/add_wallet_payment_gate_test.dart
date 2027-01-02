import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/plan/plan_limits.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/features/subscription/domain/entities/subscription.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_categories.dart';
import 'package:money_app/features/subscription/domain/entities/subscription_plan.dart';
import 'package:money_app/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/wallet/presentation/pages/add_wallet_page.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_form_page.dart';

import 'support/fake_plan_limits.dart';

/// Liên kết ngân hàng chưa mở bán — chưa được cấp gói "BankLinking" thì không thấy loại ví đó.
/// Gói "App" (nâng cấp thường) không thay thế được, vì hai loại độc lập nhau.
void main() {
  late FakePlanLimits limits;
  late _FakeSubscriptionRepository subscriptions;

  setUp(() {
    subscriptions = _FakeSubscriptionRepository();
    sl.registerLazySingleton<SubscriptionRepository>(() => subscriptions);
    limits = FakePlanLimits.premium();
    sl.registerSingleton<PlanLimitsStore>(limits);
    sl.registerLazySingleton<WalletRepository>(() => _FakeWalletRepository());
    // AddWalletPage mở WalletFormPage bằng showFullScreenSheet (bọc BlocProvider tạo
    // WalletCubit qua sl<>), không còn qua route go_router nữa.
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
  });

  tearDown(() {
    _FakeWalletRepository.wallets = const [];
    return sl.reset();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: AddWalletPage(),
    ));
    await tester.pumpAndSettle();
  }

  /// Sheet form ví đang mở với đúng loại ví đã chọn.
  WalletType? openedWalletFormType(WidgetTester tester) {
    final finder = find.byType(WalletFormPage);
    if (finder.evaluate().isEmpty) return null;
    return tester.widget<WalletFormPage>(finder).walletType;
  }

  testWidgets('chưa có gói BankLinking thì không thấy ví ngân hàng', (tester) async {
    await pumpPage(tester);

    expect(find.text('Ngân hàng'), findsNothing);
    expect(find.text('Tiền mặt'), findsOneWidget);
  });

  testWidgets('không kiểm tra được gói thì vẫn tạo được ví khác', (tester) async {
    subscriptions.fails = true;
    await pumpPage(tester);

    expect(find.text('Ngân hàng'), findsNothing);
    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();
    expect(openedWalletFormType(tester), WalletType.cash);
  });

  Wallet wallet(String id, {int? sharePermission}) => Wallet(
        id: id,
        customerId: 'c',
        name: id,
        balance: 0,
        walletType: 1,
        sharePermission: sharePermission,
      );

  testWidgets('gói miễn phí đủ 2 ví thì báo và không mở được form', (tester) async {
    limits.current = PlanLimits.free;
    _FakeWalletRepository.wallets = [wallet('a'), wallet('b')];
    await pumpPage(tester);

    expect(find.textContaining('tối đa 2 ví'), findsOneWidget);
    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();
    expect(openedWalletFormType(tester), isNull);
  });

  testWidgets('ví người khác chia sẻ không tính vào hạn mức', (tester) async {
    limits.current = PlanLimits.free;
    _FakeWalletRepository.wallets = [wallet('a'), wallet('b', sharePermission: 2)];
    await pumpPage(tester);

    expect(find.textContaining('tối đa 2 ví'), findsNothing);
    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();
    expect(openedWalletFormType(tester), WalletType.cash);
  });

  testWidgets('đã có gói BankLinking đang chạy thì thấy và vào được form tạo ví',
      (tester) async {
    subscriptions.setActive(SubscriptionCategories.bankLinking, _activeSubscription());
    await pumpPage(tester);

    await tester.tap(find.text('Ngân hàng'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(openedWalletFormType(tester), WalletType.bank);
  });

  testWidgets('có gói App nhưng không có gói BankLinking thì vẫn không thấy',
      (tester) async {
    subscriptions.setActive(SubscriptionCategories.app, _activeSubscription());
    await pumpPage(tester);

    expect(find.text('Ngân hàng'), findsNothing,
        reason: 'gói App và gói BankLinking là hai loại độc lập nhau');
  });

  /// Gói đã hết hạn (status Active nhưng endDate ở quá khứ) không tính là đã trả tiền
  /// — [Subscription.isActive] tự kiểm cả hai điều kiện, đây là chỗ dễ quên nhất khi
  /// chỉ nhìn status mà bỏ qua ngày hết hạn.
  testWidgets('gói BankLinking đã hết hạn thì vẫn coi như chưa thanh toán', (tester) async {
    subscriptions.setActive(
      SubscriptionCategories.bankLinking,
      Subscription(
        id: 'sub-cu',
        planId: 'plan-1',
        planName: 'Liên kết ngân hàng',
        planCategory: SubscriptionCategories.bankLinking,
        startDate: DateTime(2020, 1, 1),
        endDate: DateTime(2020, 2, 1),
        amount: 19000,
        status: 'Active',
      ),
    );
    await pumpPage(tester);

    expect(find.text('Ngân hàng'), findsNothing);
  });
}

Subscription _activeSubscription() => Subscription(
      id: 'sub-1',
      planId: 'plan-1',
      planName: 'Liên kết ngân hàng',
      planCategory: SubscriptionCategories.bankLinking,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime.now().add(const Duration(days: 30)),
      amount: 19000,
      status: 'Active',
    );

class _FakeSubscriptionRepository implements SubscriptionRepository {
  @override
  Future<Subscription?> getSavedSubscription({String category = SubscriptionCategories.app}) async =>
      null;

  final Map<String, Subscription?> _byCategory = {};
  bool fails = false;

  void setActive(String category, Subscription subscription) =>
      _byCategory[category] = subscription;

  @override
  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app}) async {
    if (fails) throw Exception('mất mạng');
    return _byCategory[category];
  }

  @override
  Future<List<SubscriptionPlanOption>> getPlans({String category = SubscriptionCategories.app}) async =>
      const [];

  @override
  Future<void> cancelSubscription() async {}

  @override
  Future<Subscription?> registerGooglePlay(String purchaseToken) async => null;
}

class _FakeWalletRepository implements WalletRepository {
  static List<Wallet> wallets = const [];

  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => wallets;

  @override
  Future<Wallet> createWallet(CreateWalletRequest request) async => throw UnimplementedError();

  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteWallet(String id) async {}
}

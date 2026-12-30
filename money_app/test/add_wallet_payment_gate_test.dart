import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

/// Ví ngân hàng là ví liên kết, tính phí hàng tháng — chưa có gói "BankLinking" nào
/// đang chạy thì bấm vào phải hỏi nâng cấp trước, không cho thẳng vào form tạo ví.
/// Gói "App" (nâng cấp thường) không thay thế được, vì hai loại độc lập nhau.
void main() {
  late _FakeSubscriptionRepository subscriptions;

  setUp(() {
    subscriptions = _FakeSubscriptionRepository();
    sl.registerLazySingleton<SubscriptionRepository>(() => subscriptions);
    sl.registerLazySingleton<WalletRepository>(() => _FakeWalletRepository());
    // AddWalletPage mở WalletFormPage bằng showFullScreenSheet (bọc BlocProvider tạo
    // WalletCubit qua sl<>), không còn qua route go_router nữa.
    sl.registerFactory<WalletCubit>(() => WalletCubit(_FakeWalletRepository()));
  });

  tearDown(() => sl.reset());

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

  testWidgets('chưa có gói BankLinking nào đang chạy thì bấm ví ngân hàng phải hỏi nâng cấp trước',
      (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Ngân hàng'));
    await tester.pumpAndSettle();

    expect(find.text('Cần nâng cấp gói'), findsOneWidget);
    expect(openedWalletFormType(tester), isNull);
  });

  testWidgets('bấm "Để sau" thì đóng hộp thoại, không vào form', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Ngân hàng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();

    expect(find.text('Cần nâng cấp gói'), findsNothing);
    expect(openedWalletFormType(tester), isNull);
  });

  testWidgets('đã có gói BankLinking đang chạy thì vào thẳng form tạo ví, không hỏi gì',
      (tester) async {
    subscriptions.setActive(SubscriptionCategories.bankLinking, _activeSubscription());
    await pumpPage(tester);

    await tester.tap(find.text('Ngân hàng'));
    await tester.pumpAndSettle();

    expect(find.text('Cần nâng cấp gói'), findsNothing);
    expect(openedWalletFormType(tester), WalletType.bank);
  });

  testWidgets('có gói App nhưng không có gói BankLinking thì vẫn phải hỏi nâng cấp',
      (tester) async {
    subscriptions.setActive(SubscriptionCategories.app, _activeSubscription());
    await pumpPage(tester);

    await tester.tap(find.text('Ngân hàng'));
    await tester.pumpAndSettle();

    expect(find.text('Cần nâng cấp gói'), findsOneWidget,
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

    await tester.tap(find.text('Ngân hàng'));
    await tester.pumpAndSettle();

    expect(find.text('Cần nâng cấp gói'), findsOneWidget);
  });

  testWidgets('loại ví khác không cần kiểm tra thanh toán', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Tiền mặt'));
    await tester.pumpAndSettle();

    expect(find.text('Cần nâng cấp gói'), findsNothing);
    expect(openedWalletFormType(tester), WalletType.cash);
    expect(subscriptions.callCount, 0,
        reason: 'ví không phải ngân hàng thì không cần gọi API kiểm tra thanh toán');
  });
}

Subscription _activeSubscription() => Subscription(
      id: 'sub-1',
      planId: 'plan-1',
      planName: 'Liên kết ngân hàng',
      planCategory: SubscriptionCategories.bankLinking,
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2027, 1, 1),
      amount: 19000,
      status: 'Active',
    );

class _FakeSubscriptionRepository implements SubscriptionRepository {
  final Map<String, Subscription?> _byCategory = {};
  int callCount = 0;

  void setActive(String category, Subscription subscription) =>
      _byCategory[category] = subscription;

  @override
  Future<Subscription?> getSubscription({String category = SubscriptionCategories.app}) async {
    callCount++;
    return _byCategory[category];
  }

  @override
  Future<List<SubscriptionPlanOption>> getPlans({String category = SubscriptionCategories.app}) async =>
      const [];

  @override
  Future<Subscription> subscribe(String planId) async => throw UnimplementedError();

  @override
  Future<void> cancelSubscription() async {}
}

class _FakeWalletRepository implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async =>
      const [];

  @override
  Future<Wallet> createWallet(CreateWalletRequest request) async => throw UnimplementedError();

  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteWallet(String id) async {}
}

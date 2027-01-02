import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/locale/locale_cubit.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/home/domain/entities/home_overview.dart';
import 'package:money_app/features/home/domain/repositories/home_repository.dart';
import 'package:money_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:money_app/features/home/presentation/pages/category_breakdown_detail_page.dart';
import 'package:money_app/features/home/presentation/pages/category_transactions_page.dart';
import 'package:money_app/features/home/presentation/pages/group_report_page.dart';
import 'package:money_app/features/home/presentation/pages/net_income_detail_page.dart';
import 'package:money_app/features/home/presentation/pages/report_page.dart';
import 'package:money_app/features/home/presentation/widgets/insight_comparison.dart';
import 'package:money_app/features/home/presentation/widgets/recent_transactions.dart';
import 'package:money_app/features/home/presentation/widgets/top_spending.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_period.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_detail_page.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/no_photos.dart';

final _now = DateTime.now();

const _food = Category(id: 'an', name: 'Ăn uống', icon: 'restaurant', color: '#FF6B6B', type: 2);
const _market = Category(
    id: 'cho', name: 'Đi chợ', icon: 'shopping_cart', color: '#FF6B6B', type: 2, parentCategoryId: 'an');
const _salary = Category(id: 'luong', name: 'Lương', icon: 'work', color: '#22C55E', type: 1);

class _Categories implements CategoryRepository {
  @override
  Future<List<Category>> getCategories({bool forceRefresh = false}) async =>
      const [_food, _market, _salary];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Wallets implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => const [
        Wallet(id: 'chinh', customerId: 'c', name: 'Chính', balance: 1000000, isDefault: true),
        Wallet(id: 'an', customerId: 'c', name: 'Quỹ', balance: 5000000, excludeFromTotal: true),
      ];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Transactions implements TransactionRepository {
  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      const TransactionTotals();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Home implements HomeRepository {
  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async => HomeOverview(
        month: _now.month,
        year: _now.year,
        currency: 'VND',
        totalIncome: 0,
        totalExpense: 200000,
        netAmount: -200000,
        topSpending: const [
          CategorySpending(categoryId: 'an', categoryName: 'Ăn uống', amount: 200000, percent: 100),
        ],
        recentTransactions: [
          Transaction(
            id: 't1',
            walletId: 'chinh',
            categoryId: 'an',
            categoryName: 'Ăn uống',
            description: 'Bữa trưa',
            amount: 200000,
            type: TransactionType.expense,
            transactionDate: _now,
            createdAt: _now,
          ),
        ],
      );
}

/// Đường đi từ Tổng quan vào báo cáo: bấm vào đâu thì phải tới đúng thứ vừa bấm, không
/// bắt chọn lại từ đầu.
/// Mũi tên cuối dòng, không tính mũi tên sang kỳ sau ở thanh kỳ.
Finder _rowArrows() => find.byElementPredicate((element) {
      final widget = element.widget;
      return widget is Icon &&
          widget.icon == Icons.chevron_right &&
          element.findAncestorWidgetOfExactType<IconButton>() == null;
    });

void main() {
  late AppDatabase db;

  setUpAll(() => initializeDateFormatting('vi'));

  setUp(() async {
    await sl.reset();
    registerNoPhotos();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    sl
      ..registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(prefs))
      ..registerSingleton<DateFormatCubit>(DateFormatCubit(prefs))
      ..registerSingleton<LocaleCubit>(LocaleCubit(prefs))
      ..registerSingleton<WeekStartCubit>(WeekStartCubit(prefs))
      ..registerSingleton<WalletRepository>(_Wallets())
      ..registerSingleton<CategoryRepository>(_Categories())
      ..registerSingleton<TransactionRepository>(_Transactions())
      ..registerSingleton<FinanceService>(FinanceService(FinanceLocalDataSourceImpl(db), db))
      ..registerFactory<WalletCubit>(() => WalletCubit(_Wallets()));

    for (final (id, initial, excluded) in [('chinh', 1000000.0, false), ('an', 5000000.0, true)]) {
      await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
            walletId: id,
            name: id,
            initialBalance: Value(Money.toStorage(initial)),
            isDefault: Value(!excluded),
            excludeFromTotal: Value(excluded),
          ));
    }
    await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 't1',
          walletId: 'chinh',
          categoryId: const Value('an'),
          description: 'Bữa trưa',
          amount: Money.toStorage(200000),
          transactionType: 2,
          transactionDate: _now.subtract(const Duration(seconds: 1)),
        ));
  });

  tearDown(() async {
    await db.close();
    await sl.reset();
  });

  /// Drift chạy ngoài đồng hồ giả của test nên phải chờ bằng thời gian thật.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(tester.takeException(), isNull);
  }

  Future<void> open(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(600, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeCubit(_Home())..load()),
        BlocProvider(create: (_) => WalletCubit(_Wallets())..loadWallets()),
      ],
      child: MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: page,
      ),
    ));
    await settle(tester);
  }

  /// Gỡ màn hình để các hẹn giờ gom tín hiệu được huỷ trước khi test kết thúc.
  Future<void> close(WidgetTester tester) => tester.pumpWidget(const SizedBox());

  Widget home(Widget child) => Scaffold(body: SingleChildScrollView(child: child));

  testWidgets('báo cáo: bấm danh mục vào thẳng danh mục đó', (tester) async {
    await open(tester, const ReportPage());
    await tester.tap(find.text('Ăn uống'));
    await settle(tester);

    final page = tester.widget<GroupReportPage>(find.byType(GroupReportPage));
    expect(page.initialCategory, _food);
    expect(find.text('Chọn 1 nhóm để xem báo cáo'), findsNothing);
    await close(tester);
  });

  testWidgets('báo cáo: Khoản thu và Khoản chi mở đúng chiều', (tester) async {
    await open(tester, const ReportPage());
    for (final (icon, isIncome) in [(0, true), (1, false)]) {
      // Hai mũi tên đầu là hai ô Khoản thu, Khoản chi.
      await tester.tap(_rowArrows().at(icon));
      await settle(tester);
      final page =
          tester.widget<CategoryBreakdownDetailPage>(find.byType(CategoryBreakdownDetailPage));
      expect(page.isIncomeSide, isIncome);
      expect(page.initialPeriodIndex, TransactionPeriod.current);
      await tester.tap(find.byType(BackButton));
      await settle(tester);
    }
    await close(tester);
  });

  testWidgets('chi tiết khoản chi: danh sách giao dịch gồm cả danh mục con đã gộp', (tester) async {
    await open(tester, const ReportPage());
    await tester.tap(_rowArrows().at(1));
    await settle(tester);
    await tester.tap(find.text('Danh sách giao dịch'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final page = tester.widget<CategoryTransactionsPage>(find.byType(CategoryTransactionsPage));
    expect(page.categoryIds, {'an', 'cho'});
    tester.takeException();
    await close(tester);
  });

  testWidgets('số dư bỏ ví không tính vào tổng, và có ghi chú', (tester) async {
    await open(tester, const ReportPage());

    expect(find.text('800.000 đ'), findsOneWidget);
    expect(find.textContaining('không gồm 1 ví'), findsOneWidget);
    await close(tester);
  });

  testWidgets('giao dịch đổi thì báo cáo đang mở đổi theo', (tester) async {
    await open(tester, const ReportPage());
    expect(find.text('-200.000 đ'), findsOneWidget);

    await tester.runAsync(() => db.update(db.transactionsTable).write(
        TransactionsTableCompanion(amount: Value(Money.toStorage(300000)))));
    await settle(tester);

    expect(find.text('-300.000 đ'), findsOneWidget);
    expect(find.text('700.000 đ'), findsOneWidget);
    await close(tester);
  });

  final pages = <String, Widget>{
    'báo cáo': const ReportPage(),
    'chi tiết khoản chi': const CategoryBreakdownDetailPage(
        isIncomeSide: false, title: 'x', initialPeriodIndex: TransactionPeriod.current),
    'theo nhóm': const GroupReportPage(initialPeriodIndex: TransactionPeriod.current),
    'thu nhập ròng': const NetIncomeDetailPage(initialPeriodIndex: TransactionPeriod.current),
  };
  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('thoát ra trước khi tải xong không lỗi: $name', (tester) async {
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: page,
      ));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await close(tester);
      expect(tester.takeException(), isNull);
      await settle(tester);
    });
  }

  testWidgets('tổng quan: danh mục chi nhiều nhất mở báo cáo của danh mục đó', (tester) async {
    await open(tester, home(const TopSpending()));
    await tester.tap(find.text('Ăn uống'));
    await settle(tester);

    expect(tester.widget<GroupReportPage>(find.byType(GroupReportPage)).initialCategory, _food);
    await close(tester);
  });

  testWidgets('tổng quan: giao dịch gần đây mở chi tiết', (tester) async {
    await open(tester, home(RecentTransactions(onViewAll: () {})));
    await tester.tap(find.text('Ăn uống'));
    await settle(tester);

    expect(tester.widget<TransactionDetailPage>(find.byType(TransactionDetailPage)).transaction.id,
        't1');
    await close(tester);
  });

  testWidgets('tổng quan: thẻ so sánh mở báo cáo đúng tuần, tháng', (tester) async {
    for (final (tab, title, mode) in [
      ('Tuần', 'Tuần này so với tuần trước', PeriodMode.week),
      ('Tháng', 'Tháng này so với tháng trước', PeriodMode.month),
    ]) {
      await open(tester, home(const InsightComparison()));
      await tester.tap(find.text(tab));
      await tester.pump();
      await tester.tap(find.text(title));
      await settle(tester);
      expect(tester.widget<ReportPage>(find.byType(ReportPage)).initialMode, mode);
      await close(tester);
    }
  });

  testWidgets('tổng quan: vạch đáy của hai biểu đồ so sánh thẳng hàng', (tester) async {
    await open(tester, home(const InsightComparison()));
    await tester.tap(find.text('Tháng'));
    await tester.pump();
    final labels = find.text('Tháng này');
    expect(labels, findsNWidgets(2));
    expect(tester.getTopLeft(labels.first).dy, tester.getTopLeft(labels.last).dy);
    await close(tester);
  });
}

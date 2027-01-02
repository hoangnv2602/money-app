import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/utils/money.dart';
import 'package:money_app/core/locale/locale_cubit.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/settings/week_start_cubit.dart';
import 'package:money_app/core/theme/app_theme.dart';
import 'package:money_app/core/widgets/wallet_picker.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/budget/domain/repositories/budget_repository.dart';
import 'package:money_app/features/budget/presentation/cubit/budget_cubit.dart';
import 'package:money_app/features/budget/presentation/pages/budget_list_page.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/repositories/category_repository.dart';
import 'package:money_app/features/home/domain/entities/home_overview.dart';
import 'package:money_app/features/home/domain/repositories/home_repository.dart';
import 'package:money_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:money_app/features/home/presentation/pages/category_breakdown_detail_page.dart';
import 'package:money_app/features/home/presentation/pages/category_transactions_page.dart';
import 'package:money_app/features/home/presentation/pages/debt_transactions_page.dart';
import 'package:money_app/features/home/presentation/pages/group_report_page.dart';
import 'package:money_app/features/home/presentation/pages/net_income_detail_page.dart';
import 'package:money_app/features/home/presentation/pages/report_page.dart';
import 'package:money_app/features/home/presentation/widgets/balance_card.dart';
import 'package:money_app/features/home/presentation/widgets/daily_allowance_card.dart';
import 'package:money_app/features/home/presentation/widgets/insight_comparison.dart';
import 'package:money_app/features/home/presentation/widgets/spending_insight.dart';
import 'package:money_app/features/home/presentation/widgets/monthly_report.dart';
import 'package:money_app/features/home/presentation/widgets/recent_transactions.dart';
import 'package:money_app/features/home/presentation/widgets/top_spending.dart';
import 'package:money_app/features/recurring_transaction/domain/entities/recurring_transaction.dart';
import 'package:money_app/features/recurring_transaction/domain/repositories/recurring_transaction_repository.dart';
import 'package:money_app/features/recurring_transaction/presentation/cubit/recurring_transaction_cubit.dart';
import 'package:money_app/features/recurring_transaction/presentation/pages/recurring_transaction_list_page.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_period.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/presentation/cubit/transaction_cubit.dart';
import 'package:money_app/features/transaction/presentation/pages/balance_adjustment_page.dart';
import 'package:money_app/features/transaction/presentation/pages/transaction_detail_page.dart';
import 'package:money_app/features/transaction/presentation/pages/transfer_page.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_field.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:money_app/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:money_app/features/wallet/presentation/pages/savings_goal_list_page.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_detail_page.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_form_page.dart';
import 'package:money_app/features/wallet/presentation/pages/wallet_overview_page.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/no_photos.dart';

/// Số trăm tỷ trên máy hẹp nhất. Trước đây nhiều màn xếp số cạnh nhau hoặc để số tiền
/// không giới hạn bề rộng, số lớn là tràn hàng, xuống dòng hoặc bị cắt thành "123.45…".
const double _big = 123456789000;
const double _bigger = 234567890000;

final _now = DateTime.now();

Transaction _tx(String id, TransactionType type) => Transaction(
      id: id,
      walletId: 'w1',
      walletName: 'Tài khoản ngân hàng',
      categoryId: type.isOutgoing ? 'chi' : 'thu',
      categoryName: 'Hoá đơn và tiện ích',
      description: 'Thanh toán hợp đồng',
      amount: _big,
      type: type,
      transactionDate: _now.subtract(const Duration(seconds: 1)),
      createdAt: _now,
    );

final _transactions = [
  _tx('t1', TransactionType.income),
  _tx('t2', TransactionType.expense),
  _tx('t3', TransactionType.debt),
];

final _wallets = [
  Wallet(id: 'w1', customerId: 'c', name: 'Tài khoản ngân hàng', balance: _big, isDefault: true),
  Wallet(id: 'w2', customerId: 'c', name: 'Đầu tư chứng khoán', balance: -_big),
  Wallet(
    id: 'w3',
    customerId: 'c',
    name: 'Mua nhà',
    balance: _big,
    walletType: 4,
    targetAmount: _bigger,
    targetDate: _now.add(const Duration(days: 300)),
  ),
  Wallet(
    id: 'w4',
    customerId: 'c',
    name: 'Thẻ tín dụng ngân hàng',
    balance: -_big,
    walletType: 5,
    creditLimit: _bigger,
    statementDay: 20,
    paymentDueDay: _now.day,
  ),
];

class _Wallets implements WalletRepository {
  @override
  Future<List<Wallet>> getWallets({String? customerId, bool forceRefresh = false}) async => _wallets;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Transactions implements TransactionRepository {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async =>
      page == 1 ? _transactions : const [];
  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    String currency = 'VND',
    DateTime? startDate,
    DateTime? endDate,
  }) async =>
      const TransactionTotals(income: _bigger, expense: _big, count: 3);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _expenseCategory = Category(id: 'chi', name: 'Hoá đơn và tiện ích', icon: 'receipt', color: '#EF4444', type: 2);
const _incomeCategory = Category(id: 'thu', name: 'Lương và thưởng', icon: 'payments', color: '#22C55E', type: 1);

class _Categories implements CategoryRepository {
  @override
  Future<List<Category>> getCategories({int? type, bool forceRefresh = false}) async =>
      const [_expenseCategory, _incomeCategory];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Home implements HomeRepository {
  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async => HomeOverview(
        month: _now.month,
        year: _now.year,
        currency: 'VND',
        totalIncome: _bigger,
        totalExpense: _big,
        netAmount: _bigger - _big,
        previousMonthExpense: _big,
        averageDailyExpense: _big,
        topSpending: const [
          CategorySpending(
              categoryId: 'chi', categoryName: 'Hoá đơn và tiện ích', amount: _big, percent: 100),
        ],
        recentTransactions: _transactions,
        balances: const [
          CurrencyTotal(currency: 'VND', total: _big, walletCount: 2),
          CurrencyTotal(currency: 'USD', total: _big, walletCount: 1),
        ],
        excludedWalletCount: 3,
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Budgets implements BudgetRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getBudgets || invocation.memberName == #getBudgetsInRange) {
      Budget budget(String id, String? category, double spent) => Budget.fromJson({
            'id': id,
            'customerId': 'c',
            'name': 'Tổng cộng',
            'categoryId': category,
            'amount': _bigger,
            'spentAmount': spent,
            'remainingAmount': _bigger - spent,
            'usagePercent': spent / _bigger * 100,
            'currency': 'VND',
            'periodType': 2,
            'startDate': DateTime.utc(_now.year, _now.month).toIso8601String(),
            'endDate': DateTime.utc(_now.year, _now.month + 1, 0).toIso8601String(),
            'isActive': true,
            'createdAt': _now.toIso8601String(),
          });
      return Future.value([budget('b1', null, _big), budget('b2', 'chi', _bigger * 2)]);
    }
    return super.noSuchMethod(invocation);
  }
}

class _Recurring implements RecurringTransactionRepository {
  @override
  Future<List<RecurringTransaction>?> getSavedRecurringTransactions() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getRecurringTransactions) {
      return Future.value([
        RecurringTransaction(
          id: 'r1',
          customerId: 'c',
          walletId: 'w1',
          walletName: 'Tài khoản ngân hàng',
          categoryId: 'chi',
          categoryName: 'Hoá đơn và tiện ích',
          amount: _big,
          description: 'Tiền thuê nhà',
          frequency: RecurringFrequency.values.last,
          nextOccurrence: _now,
          createdAt: _now,
        ),
      ]);
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  late AppDatabase database;

  setUpAll(() async {
    await initializeDateFormatting('vi');
    // Font mặc định của test vẽ mỗi chữ thành một ô vuông, rộng gấp đôi chữ thật.
    final fonts = '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';
    final loader = FontLoader('Roboto');
    for (final name in ['Regular', 'Medium', 'Bold']) {
      loader.addFont(
          Future.value(ByteData.sublistView(File('$fonts/Roboto-$name.ttf').readAsBytesSync())));
    }
    await loader.load();
  });

  setUp(() async {
    await sl.reset();
    registerNoPhotos();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(prefs));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(prefs));
    sl.registerSingleton<LocaleCubit>(LocaleCubit(prefs));
    sl.registerSingleton<WeekStartCubit>(WeekStartCubit(prefs));
    sl.registerSingleton<WalletRepository>(_Wallets());
    sl.registerSingleton<TransactionRepository>(_Transactions());
    sl.registerSingleton<CategoryRepository>(_Categories());
    sl.registerSingleton<HomeRepository>(_Home());
    sl.registerSingleton<BudgetRepository>(_Budgets());
    sl.registerSingleton<RecurringTransactionRepository>(_Recurring());
    sl.registerFactory<WalletCubit>(() => WalletCubit(sl<WalletRepository>()));
    sl.registerFactory<TransactionCubit>(() => TransactionCubit(sl<TransactionRepository>()));
    sl.registerFactory<HomeCubit>(() => HomeCubit(sl<HomeRepository>()));
    sl.registerFactory<BudgetCubit>(() => BudgetCubit(sl<BudgetRepository>()));
    sl.registerFactory<RecurringTransactionCubit>(
        () => RecurringTransactionCubit(sl<RecurringTransactionRepository>()));

    database = AppDatabase.forTesting(NativeDatabase.memory());
    sl.registerSingleton<FinanceService>(
      FinanceService(FinanceLocalDataSourceImpl(database), database),
    );
    await database.into(database.walletsTable).insert(WalletsTableCompanion.insert(
        walletId: 'w1', name: 'Tài khoản', isDefault: const Value(true)));
    for (final (i, category, type, amount) in [
      (1, 'thu', 1, _bigger),
      (2, 'chi', 2, _big),
      (3, 'thu', 3, _big),
    ]) {
      await database.into(database.transactionsTable).insert(TransactionsTableCompanion.insert(
          transactionId: 't$i',
          walletId: 'w1',
          categoryId: Value(category),
          description: 'x',
          amount: Money.toStorage(amount),
          transactionType: type,
          transactionDate: _now.subtract(const Duration(seconds: 1))));
    }
  });

  tearDown(() async {
    await database.close();
    await sl.reset();
  });

  /// Số tiền đứng riêng, không nằm giữa một câu — câu dài thì xuống dòng là bình thường.
  final money = RegExp(r'^[+\-]?\d{1,3}(\.\d{3}){2,}( (đ|USD))?( / \d{1,3}(\.\d{3}){2,}( đ)?)?$|^\d+(,\d)?(tỷ|tr)$');

  Future<void> check(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(320, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.theme.copyWith(
          textTheme: AppTheme.theme.textTheme.apply(fontFamily: 'Roboto')),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<HomeCubit>()..load()),
          BlocProvider(create: (_) => sl<WalletCubit>()..loadWallets()),
        ],
        child: page,
      ),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 400));
    }

    expect(tester.takeException(), isNull);

    final problems = <String>[];
    var found = 0;
    for (final element in find.byType(RichText).evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      if (!money.hasMatch(text)) continue;
      found++;
      final fontSize = paragraph.text.style?.fontSize ?? 14;
      final rect = MatrixUtils.transformRect(
          paragraph.getTransformTo(null), Offset.zero & paragraph.size);
      final shown = fontSize * rect.height / paragraph.size.height;
      if (paragraph.didExceedMaxLines) problems.add('"$text" bị cắt');
      if (paragraph.size.height > fontSize * 2) problems.add('"$text" bị xuống dòng');
      if (shown < 9) problems.add('"$text" nhỏ quá: ${shown.toStringAsFixed(1)}');
      // Hàng thẻ ví cuộn ngang thì thẻ sau nằm ngoài màn hình là đúng.
      final scrollsSideways =
          Scrollable.maybeOf(element, axis: Axis.horizontal)?.widget is Scrollable &&
              page is Scaffold;
      if (rect.right > 320.5 && !scrollsSideways) problems.add('"$text" tràn ra ngoài');
    }
    expect(problems, isEmpty);
    expect(found, greaterThan(0), reason: 'màn hình không hiện số tiền nào thì test vô nghĩa');
  }

  Widget scroll(Widget child) => Scaffold(
        body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
      );

  final month = DateTime(_now.year, _now.month);
  final monthEnd = DateTime(_now.year, _now.month + 1).subtract(const Duration(seconds: 1));

  final screens = <String, Widget Function()>{
    'tổng quan: số dư và ví': () => scroll(const BalanceCard()),
    'tổng quan: hôm nay còn tiêu được': () => scroll(DailyAllowanceCard(onTap: () {})),
    'tổng quan: báo cáo tháng': () => scroll(const MonthlyReport()),
    'tổng quan: so sánh': () => scroll(const InsightComparison()),
    'tổng quan: chi nhiều nhất': () => scroll(const TopSpending()),
    'tổng quan: giao dịch gần đây': () => scroll(RecentTransactions(onViewAll: () {})),
    'báo cáo': () => const ReportPage(),
    'báo cáo: thu nhập ròng': () =>
        const NetIncomeDetailPage(initialPeriodIndex: TransactionPeriod.current),
    'báo cáo: theo danh mục': () => const CategoryBreakdownDetailPage(
        isIncomeSide: false, title: 'Khoản chi', initialPeriodIndex: TransactionPeriod.current),
    'báo cáo: theo nhóm': () => const GroupReportPage(
        initialPeriodIndex: TransactionPeriod.current, initialCategory: _expenseCategory),
    'giao dịch của danh mục': () =>
        CategoryTransactionsPage(title: 'Khoản chi', start: month, end: monthEnd),
    'khoản vay': () =>
        DebtTransactionsPage(type: TransactionType.debt, start: month, end: monthEnd),
    'ngân sách': () => const BudgetListPage(),
    'giao dịch định kỳ': () => const RecurringTransactionListPage(),
    'chi tiết giao dịch': () => TransactionDetailPage(transaction: _transactions.first),
    'mục tiêu tiết kiệm': () => const SavingsGoalListPage(),
    'ví của tôi': () => WalletOverviewPage(homeCubit: sl<HomeCubit>()..load()),
    'chi tiết thẻ tín dụng': () => const WalletDetailPage(walletId: 'w4'),
    'sửa thẻ tín dụng': () => WalletFormPage.edit(_wallets.last),
    'chuyển tiền': () => const TransferPage(fromWalletId: 'w1'),
    'điều chỉnh số dư': () => const BalanceAdjustmentPage(walletId: 'w1'),
    'ô nhập số tiền': () => scroll(AmountField(
        label: 'Số tiền', expression: '123456789000', currency: 'VND', isOpen: false,
        onTap: () {}, onClear: () {}, onConvertTap: () {})),
  };

  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('số trăm tỷ trên màn hình 320: $name', (tester) => check(tester, build()));
  }

  testWidgets('điều chỉnh số dư: chưa nhập thì không báo là đã khớp', (tester) async {
    await check(tester, const BalanceAdjustmentPage(walletId: 'w1'));
    expect(find.text('Số dư hiện tại'), findsOneWidget);
    expect(find.textContaining('đã khớp'), findsNothing);
  });

  testWidgets('số trăm tỷ trên màn hình 320: câu tổng kết chi tiêu', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: BlocProvider(
        create: (_) => sl<HomeCubit>()..load(),
        child: scroll(const SpendingInsight()),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('123.456.789.000'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('số trăm tỷ trên màn hình 320: chọn ví', (tester) async {
    await check(
      tester,
      Builder(
        builder: (context) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (ModalRoute.of(context)?.isCurrent ?? false) {
              showWalletPicker(context: context, wallets: _wallets);
            }
          });
          return const Scaffold();
        },
      ),
    );
  });
}

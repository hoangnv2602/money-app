import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/locale/locale_cubit.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/utils/app_date_format.dart';
import 'package:money_app/core/utils/app_money_format.dart';
import 'package:money_app/features/home/presentation/pages/category_transactions_page.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Transactions implements TransactionRepository {
  final List<Transaction> items;
  _Transactions(this.items);

  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
    bool forceRefresh = false,
  }) async => items;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late AppDatabase database;

  setUp(() async {
    await sl.reset();
    await initializeDateFormatting('vi');
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<MoneyFormatCubit>(MoneyFormatCubit(prefs));
    sl.registerSingleton<DateFormatCubit>(DateFormatCubit(prefs));
    sl.registerSingleton<LocaleCubit>(LocaleCubit(prefs));

    database = AppDatabase.forTesting(NativeDatabase.memory());
    sl.registerSingleton<FinanceService>(
      FinanceService(FinanceLocalDataSourceImpl(database), database),
    );
  });

  tearDown(() async {
    await database.close();
    await sl.reset();
  });

  group('dấu của số tiền', () {
    test('kiểu mặc định', () {
      expect(AppMoneyFormat.signed(50000, 'VND', positive: true), '+50.000 đ');
      expect(AppMoneyFormat.signed(50000, 'VND', positive: false), '-50.000 đ');
      expect(AppMoneyFormat.signed(0, 'VND', positive: false), '0 đ');
    });

    test('bật kiểu +/- thì không bị hai dấu', () async {
      await sl<MoneyFormatCubit>().setNegativeStyle(NegativeAmountStyle.plusMinusSign);
      expect(AppMoneyFormat.signed(50000, 'VND', positive: true), '+50.000 đ');
      expect(AppMoneyFormat.signed(50000, 'VND', positive: false), '-50.000 đ');
      expect(AppMoneyFormat.signed(0, 'VND', positive: true), '0 đ');
    });
  });

  test('ngày/tháng theo đúng thứ tự đã chọn', () async {
    final date = DateTime(2026, 8, 28);
    expect(AppDateFormat.dayMonth(date), '28/08');
    expect(AppDateFormat.weekdayDate(date, 'vi'), 'Thứ Sáu, 28/08/2026');

    await sl<DateFormatCubit>().setPattern(AppDatePattern.ymd);
    expect(AppDateFormat.dayMonth(date), '08-28');
    await sl<DateFormatCubit>().setPattern(AppDatePattern.mdySlash);
    expect(AppDateFormat.dayMonth(date), '08/28');
  });

  testWidgets('xem gộp mọi ví thì khoản USD không cộng vào tổng VND', (tester) async {
    await tester.runAsync(() async {
      for (final (id, currency, isDefault) in [('vnd', 'VND', true), ('usd', 'USD', false)]) {
        await database.into(database.walletsTable).insert(WalletsTableCompanion.insert(
            walletId: id, name: id, currency: Value(currency), isDefault: Value(isDefault)));
      }
    });

    Transaction expense(String walletId, double amount) => Transaction(
          id: '$walletId-$amount',
          walletId: walletId,
          categoryId: 'c',
          description: 'chi $walletId',
          amount: amount,
          type: TransactionType.expense,
          transactionDate: DateTime(2026, 12, 1, 10),
          createdAt: DateTime(2026, 12, 1, 10),
        );
    sl.registerSingleton<TransactionRepository>(
      _Transactions([expense('vnd', 65000), expense('vnd', 5000), expense('usd', 40)]),
    );

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: CategoryTransactionsPage(
        title: 'Khoản chi',
        start: DateTime(2026, 12),
        end: DateTime(2026, 12, 31),
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();

    expect(find.text('-70.000 đ'), findsOneWidget);
    expect(find.text('chi usd'), findsNothing);
  });
}

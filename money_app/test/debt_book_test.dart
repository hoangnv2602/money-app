import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/finance/finance_calculator.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/settings/date_format_cubit.dart';
import 'package:money_app/core/settings/money_format_cubit.dart';
import 'package:money_app/core/locale/locale_cubit.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/features/debt/domain/rename_debt_person.dart';
import 'package:money_app/features/debt/presentation/pages/debt_book_page.dart';
import 'package:money_app/features/debt/presentation/pages/debt_person_page.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/repositories/transaction_repository.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/transaction/presentation/widgets/amount_keypad.dart';
import 'package:money_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoRemote implements TransactionRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  final now = DateTime(2026, 12, 31, 12);

  TxnRow row(int type, int amount, String? who,
          {String currency = 'VND', int day = 1, DateTime? due, bool shared = false}) =>
      TxnRow(
        walletId: currency,
        amount: amount,
        type: type,
        date: DateTime(2026, 12, day),
        currency: currency,
        counterparty: who,
        dueDate: due,
        isShared: shared,
      );

  group('tính nợ', () {
    test('cho vay trừ thu nợ, gộp các cách viết của cùng một tên', () {
      final debts = FinanceCalculator.debts(now: now, rows: [
        row(TxnType.debtOut, 1500, 'lan'),
        row(TxnType.debt, 500, ' Lan ', day: 5),
        row(TxnType.debt, 2000, 'Minh'),
        row(TxnType.debtOut, 2000, 'Minh', day: 3),
      ]);

      expect({for (final d in debts) d.name: d.net}, {'Lan': 1000, 'Minh': 0});
    });

    test('không cộng USD với VND, không tính ví người khác, khoản ngày sau, khoản chi', () {
      final debts = FinanceCalculator.debts(now: DateTime(2026, 12, 10), rows: [
        row(TxnType.debtOut, 100, 'Lan'),
        row(TxnType.debtOut, 40, 'Lan', currency: 'USD'),
        row(TxnType.debtOut, 999, 'Lan', shared: true),
        row(TxnType.debtOut, 999, 'Lan', day: 20),
        row(TxnType.expense, 999, 'Lan'),
        row(TxnType.debtOut, 999, null),
      ]);

      expect({for (final d in debts) d.currency: d.net}, {'VND': 100, 'USD': 40});
      expect(
        FinanceCalculator.unnamedDebtCount(now: now, rows: [
          row(TxnType.debt, 1, null),
          row(TxnType.debt, 1, ' '),
          row(TxnType.debt, 1, 'Lan'),
          row(TxnType.expense, 1, null),
        ]),
        2,
      );
    });

    test('hạn trả lấy của khoản cũ nhất chưa trả hết, trả xong thì hết hạn', () {
      final jan = DateTime(2027, 1, 5), feb = DateTime(2027, 2, 5);
      final loans = [
        row(TxnType.debtOut, 100, 'Lan', day: 1, due: jan),
        row(TxnType.debtOut, 200, 'Lan', day: 2, due: feb),
      ];
      DateTime? dueAfterPaying(int amount) => FinanceCalculator.debts(
              now: now, rows: [...loans, row(TxnType.debt, amount, 'Lan', day: 9)])
          .single
          .dueDate;

      expect(dueAfterPaying(99), jan);
      expect(dueAfterPaying(100), feb);
      expect(dueAfterPaying(300), isNull);
    });
  });

  test('số lẻ không bị làm tròn mất, trừ VND', () {
    expect(AmountKeypad.plain(12.5, currency: 'USD'), '12.50');
    expect(AmountKeypad.plain(12, currency: 'USD'), '12');
    expect(AmountKeypad.plain(33333.333, currency: 'VND'), '33333');
  });

  group('lưu tại máy', () {
    late AppDatabase db;
    late TransactionRepositoryImpl repository;
    late FinanceService finance;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(walletId: 'w', name: 'Ví'));
      finance = FinanceService(FinanceLocalDataSourceImpl(db), db, clock: () => now);
      repository = TransactionRepositoryImpl(
        remoteDataSource: _NoRemote(),
        localDataSource: TransactionLocalDataSourceImpl(db),
        financeService: finance,
        outbox: SyncDao(db),
      );
    });
    tearDown(() => db.close());

    Future<String> lend() async => (await repository.createTransaction(CreateTransactionRequest(
          walletId: 'w',
          categoryId: 'c',
          description: 'Cho vay',
          amount: 1500,
          transactionType: TxnType.debtOut,
          transactionDate: DateTime(2026, 12, 1),
          counterparty: 'Lan',
          dueDate: DateTime(2027, 1, 5),
        )))
            .id;

    Future<Map<String, dynamic>> lastPayload() async {
      final rows = await db.select(db.syncQueue).get();
      return jsonDecode(rows.last.payload) as Map<String, dynamic>;
    }

    test('ghi được tên và hạn, gửi lên server đúng ngày lịch', () async {
      await lend();

      final debt = (await finance.debts()).single;
      expect((debt.name, debt.net, debt.dueDate), ('Lan', 150000, DateTime(2027, 1, 5)));
      expect(await lastPayload(), containsPair('dueDate', '2027-01-05T00:00:00.000Z'));
      expect((await repository.getTransactions()).single.subtitle, 'Lan');
    });

    test('sửa số tiền giữ nguyên tên; đổi thành khoản chi thì tên và hạn mất theo', () async {
      final id = await lend();

      final edited = await repository.updateTransaction(id, const UpdateTransactionRequest(amount: 9));
      expect((edited.counterparty, edited.dueDate), ('Lan', DateTime(2027, 1, 5)));

      await repository.updateTransaction(id, const UpdateTransactionRequest(transactionType: 2));
      expect(await finance.debts(), isEmpty);
      final payload = await lastPayload();
      expect(payload['counterparty'], '');
      expect(payload['dueDate'], startsWith('0001-01-01'));
    });

    Future<void> add(String? who, int type, {DateTime? on}) =>
        repository.createTransaction(CreateTransactionRequest(
          walletId: 'w', categoryId: 'c', description: 'x', amount: 700,
          transactionType: type, transactionDate: on ?? DateTime(2026, 12, 2), counterparty: who,
        ));

    test('gộp người thì đổi mọi khoản của người đó, kể cả khoản ghi trước, và xếp hàng gửi lên', () async {
      await lend();
      await add('Lân', TxnType.debt);
      await add(' lân', TxnType.debt, on: DateTime(2027, 2, 1));
      await add('Minh', TxnType.debt);

      await renameDebtPerson('Lân', 'Lan', transactions: repository, finance: finance);

      expect({for (final d in await finance.debts()) d.name: d.net}, {'Lan': 80000, 'Minh': -70000});
      final names = (await repository.getTransactions()).map((t) => t.counterparty).toList()..sort();
      expect(names, ['Lan', 'Lan', 'Lan', 'Minh']);
      expect(await lastPayload(), containsPair('counterparty', 'Lan'));
    });

    testWidgets('người có tên gần giống thì mời gộp, hỏi lại rồi mới gộp', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await sl.reset();
      sl
        ..registerSingleton<FinanceService>(finance)
        ..registerSingleton<TransactionRepository>(repository)
        ..registerSingleton(MoneyFormatCubit(prefs))
        ..registerSingleton(DateFormatCubit(prefs))
        ..registerSingleton(LocaleCubit(prefs));
      addTearDown(sl.reset);
      await tester.runAsync(() async {
        await lend();
        await add('Lân', TxnType.debt);
      });
      Future<void> settle() async {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      await tester.pumpWidget(const MaterialApp(
        locale: Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: DebtPersonPage(name: 'Lân', currency: 'VND'),
      ));
      await settle();
      await tester.tap(find.text('Gộp với Lan'));
      await settle();
      expect(find.text('Gộp Lân vào Lan?'), findsOneWidget);
      await tester.tap(find.text('Gộp'));
      await settle();
      await settle();

      expect(find.text('Lan'), findsOneWidget);
      expect(find.textContaining('Gộp với'), findsNothing);
      expect(find.textContaining('800'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('sổ nợ hiện hai chiều và khoản chưa ghi tên', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await sl.reset();
      sl
        ..registerSingleton<FinanceService>(finance)
        ..registerSingleton<TransactionRepository>(repository)
        ..registerSingleton(MoneyFormatCubit(prefs))
        ..registerSingleton(DateFormatCubit(prefs))
        ..registerSingleton(LocaleCubit(prefs));
      addTearDown(sl.reset);

      await tester.runAsync(() async {
        await lend();
        for (final (who, type) in [('Minh', TxnType.debt), (null, TxnType.debt)]) {
          await repository.createTransaction(CreateTransactionRequest(
            walletId: 'w', categoryId: 'c', description: 'x', amount: 700,
            transactionType: type, transactionDate: DateTime(2026, 12, 2), counterparty: who,
          ));
        }
      });

      await tester.pumpWidget(const MaterialApp(
        locale: Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: DebtBookPage(),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();

      expect(find.text('Lan'), findsOneWidget);
      expect(find.text('Minh'), findsOneWidget);
      expect(find.text('Người khác nợ mình'), findsNWidgets(2));
      expect(find.text('1 khoản chưa ghi tên người'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });
}

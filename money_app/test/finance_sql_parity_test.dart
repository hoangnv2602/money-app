import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_calculator.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';

/// Lọc và cộng sẵn bằng SQL phải ra đúng số như cộng từ cả sổ.
void main() {
  final random = Random(7);
  const currencies = {'a': 'VND', 'b': 'VND', 'usd': 'USD', 'shared': 'VND'};
  late AppDatabase db;
  late FinanceLocalDataSourceImpl local;
  late List<TxnRow> all;

  DateTime anyTime() => DateTime(2026, 1 + random.nextInt(6), 1 + random.nextInt(28),
      random.nextInt(24), random.nextInt(60), random.nextInt(60));

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    for (final MapEntry(key: id, value: currency) in currencies.entries) {
      await db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
            walletId: id,
            customerId: const Value('c'),
            name: id,
            currency: Value(currency),
            sharePermission: Value(id == 'shared' ? 2 : null),
          ));
    }
    for (var i = 0; i < 800; i++) {
      await db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
            transactionId: '$i',
            walletId: currencies.keys.elementAt(random.nextInt(4)),
            description: '',
            amount: 1 + random.nextInt(1000000),
            transactionType: 1 + random.nextInt(8),
            transactionDate: anyTime(),
            excludeFromReport: Value(random.nextInt(10) == 0),
            isDeleted: Value(random.nextInt(20) == 0),
          ));
    }
    all = await FinanceLocalDataSourceImpl(db).getRows();
    // Nguồn riêng, chưa giữ sẵn cả sổ: có sẵn thì getRowsIn trả luôn cả sổ và không kiểm được gì.
    local = FinanceLocalDataSourceImpl(db);
  });
  tearDown(() => db.close());

  test('tổng thu chi của một kỳ', () async {
    for (var i = 0; i < 30; i++) {
      final a = anyTime(), b = anyTime();
      final start = i % 5 == 0 ? null : (a.isBefore(b) ? a : b);
      final end = i % 7 == 1 ? null : (a.isBefore(b) ? b : a);
      if (start == null && end == null) continue;
      final rows = await local.getRowsIn(start: start, end: end);
      expect(rows.length, lessThan(all.length));
      for (final wallet in [null, 'a', 'shared']) {
        Totals of(List<TxnRow> rows) => FinanceCalculator.totals(
            rows: rows, currency: 'VND', walletId: wallet, start: start, end: end);
        final fast = of(rows), full = of(all);
        expect(
          [fast.count, fast.income, fast.expense, fast.transferIn, fast.transferOut, fast.excludedExpense],
          [full.count, full.income, full.expense, full.transferIn, full.transferOut, full.excludedExpense],
        );
      }
    }
  });

  test('số dư ví tới một thời điểm', () async {
    for (var i = 0; i < 30; i++) {
      final upTo = anyTime();
      final rows = await local.getBalanceRows(upTo: upTo);
      for (final wallet in currencies.keys) {
        int of(List<TxnRow> rows) => FinanceCalculator.walletBalance(
            walletId: wallet, initialBalance: 5, rows: rows, upTo: upTo);
        expect(of(rows), of(all), reason: '$wallet $upTo');
      }
    }
  });

  test('phát sinh từng ngày', () async {
    Map<DateTime, int> byDay(List<TxnRow> rows) {
      final days = <DateTime, int>{};
      for (final row in rows) {
        final d = row.date.toLocal();
        days.update(DateTime(d.year, d.month, d.day),
            (v) => v + TxnType.balanceSign(row.type) * row.amount,
            ifAbsent: () => TxnType.balanceSign(row.type) * row.amount);
      }
      return days;
    }

    expect(byDay(await local.getBalanceRows(byQuarterHour: true)), byDay(all));
  });
}

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';

/// Sổ vài nghìn giao dịch: giữ kết quả đọc cho nhanh nhưng không bao giờ được trả số cũ.
void main() {
  late AppDatabase db;
  late FinanceLocalDataSourceImpl finance;

  TransactionsTableCompanion tx(int i) => TransactionsTableCompanion.insert(
        transactionId: 't$i',
        walletId: 'w',
        description: 'x',
        amount: 100,
        transactionType: 2,
        transactionDate: DateTime(2026, 1, 1).add(Duration(hours: i)),
      );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    finance = FinanceLocalDataSourceImpl(db);
    await db.into(db.walletsTable).insert(
          WalletsTableCompanion.insert(walletId: 'w', name: 'Ví', currency: const Value('USD')),
        );
    await db.batch((b) => b.insertAll(db.transactionsTable, [for (var i = 0; i < 450; i++) tx(i)]));
  });
  tearDown(() => db.close());

  test('hỏi nhiều lần chỉ đọc một lần, sổ hoặc ví đổi là đọc lại ngay', () async {
    final first = await finance.getRows();
    expect(first.length, 450);
    expect(identical(await finance.getRows(), first), isTrue);

    await db.into(db.transactionsTable).insert(tx(450));
    expect((await finance.getRows()).length, 451);

    await db.transaction(() async {
      for (var i = 451; i < 454; i++) {
        await db.into(db.transactionsTable).insert(tx(i));
      }
    });
    expect((await finance.getRows()).length, 454);

    await (db.delete(db.transactionsTable)..where((t) => t.transactionId.equals('t0'))).go();
    expect((await finance.getRows()).length, 453);

    await db.update(db.walletsTable).write(const WalletsTableCompanion(currency: Value('VND')));
    expect((await finance.getRows()).first.currency, 'VND');
  });

  test('ghi xen vào lúc đang đọc dở thì lần sau vẫn thấy khoản mới', () async {
    final reading = finance.getRows();
    await db.into(db.transactionsTable).insert(tx(450));
    await reading;
    expect((await finance.getRows()).length, 451);
  });

  test('danh sách dài đọc theo nhóm vẫn đủ và đúng thứ tự', () async {
    final source = TransactionLocalDataSourceImpl(db);
    final all = await source.getTransactions();
    expect(all.length, 450);
    expect((all.first.id, all.last.id, all.first.walletName), ('t449', 't0', 'Ví'));
    expect([for (final t in await source.getTransactions(limit: 2)) t.id], ['t449', 't448']);
  });
}

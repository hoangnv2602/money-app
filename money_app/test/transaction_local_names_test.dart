import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/utils/category_icons.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/utils/app_percent.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';

/// Bảng giao dịch trong máy chỉ lưu id. Sổ giao dịch đọc từ đó nên từng hiện icon mặc
/// định, mất tên ví, và tìm theo tên danh mục không ra gì.
void main() {
  late AppDatabase db;
  late TransactionLocalDataSourceImpl source;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    source = TransactionLocalDataSourceImpl(db);

    for (final (id, name) in [('w1', 'Vietcombank'), ('w2', 'Momo')]) {
      await db
          .into(db.walletsTable)
          .insert(WalletsTableCompanion.insert(walletId: id, name: name));
    }
    await db.into(db.categoriesTable).insert(CategoriesTableCompanion.insert(
          categoryId: 'c1',
          name: 'Nhà cửa',
          icon: const Value('home'),
          color: const Value('#EF4444'),
          type: 2,
        ));
  });
  tearDown(() => db.close());

  Future<void> tx(String id, {String? category, int type = 2, String? counter}) =>
      db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
            transactionId: id,
            walletId: 'w1',
            categoryId: Value(category),
            description: 'Tiền nhà hàng tháng',
            amount: 600000000,
            transactionType: type,
            transactionDate: DateTime(2026, 12, 5),
            counterWalletId: Value(counter),
          ));

  test('đọc từ máy vẫn có tên, icon, màu danh mục và tên ví', () async {
    await tx('t1', category: 'c1');

    final row = (await source.getTransactions()).single;

    expect(row.title, 'Nhà cửa');
    expect(row.subtitle, 'Tiền nhà hàng tháng');
    expect(row.categoryIcon, 'home');
    expect(row.categoryColor, categoryIconColor('home'));
    expect(row.walletName, 'Vietcombank');
    expect((await source.getTransaction('t1'))?.categoryName, 'Nhà cửa');
  });

  test('chuyển tiền có tên ví bên kia', () async {
    await tx('t1', type: 4, counter: 'w2');

    expect((await source.getTransactions()).single.counterWalletName, 'Momo');
  });

  test('danh mục không có trong máy thì để trống, không sập', () async {
    await tx('t1', category: 'không-có');

    final row = (await source.getTransactions()).single;
    expect(row.categoryName, isNull);
    expect(row.title, 'Tiền nhà hàng tháng');
  });

  test('đổi tên danh mục thì giao dịch cũ hiện tên mới và màn hình được báo', () async {
    await tx('t1', category: 'c1');
    final notified = expectLater(FinanceLocalDataSourceImpl(db).watchChanges(), emits(anything));

    await db.update(db.categoriesTable).write(const CategoriesTableCompanion(name: Value('Nhà trọ')));

    await notified;
    expect((await source.getTransactions()).single.title, 'Nhà trọ');
  });

  test('phần trăm tiến độ bỏ phần lẻ, chưa đủ thì không hiện 100%', () {
    expect(progressPercentText(5556000 / 20000000 * 100), '27%');
    expect(progressPercentText(99.6), '99%');
    expect(progressPercentText(100), '100%');
    expect(progressPercentText(0.29 * 100), '29%');
  });
}

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/utils/money.dart';

void main() {
  group('Money', () {
    test('đi và về không mất mát', () {
      for (final amount in [
        0.0,
        1000.0,
        10235000.0,
        40.07,
        0.01,
        999999999.99,
      ]) {
        expect(Money.fromStorage(Money.toStorage(amount)), amount);
      }
    });

    test('làm tròn thay vì cắt đuôi', () {
      // 40.07 * 100 trong double ra 4006.9999...; cắt đuôi sẽ mất một xu.
      expect(Money.toStorage(40.07), 4007);
      expect(Money.toStorage(1.15), 115);
    });

    test('cộng bằng số nguyên không trôi như cộng double', () {
      // Cùng một phép cộng, làm bằng double thì lệch.
      var asDouble = 0.0;
      var asInt = 0;
      for (var i = 0; i < 1000; i++) {
        asDouble += 0.07;
        asInt += Money.toStorage(0.07);
      }

      expect(Money.fromStorage(asInt), 70.0);
      expect(
        asDouble,
        isNot(70.0),
        reason: 'đây chính là lý do đổi sang số nguyên',
      );
    });

    test('số tiền VND lớn vẫn nằm gọn trong int64', () {
      const oneTrillionDong = 1000000000000.0;
      expect(
        Money.fromStorage(Money.toStorage(oneTrillionDong)),
        oneTrillionDong,
      );
    });
  });

  group('schema v3', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('bảng dựng được và giữ nguyên số tiền', () async {
      await db
          .into(db.transactionsTable)
          .insert(
            TransactionsTableCompanion.insert(
              transactionId: 'tx-1',
              walletId: 'w-1',
              description: 'Ăn trưa',
              amount: Money.toStorage(10235000),
              transactionType: 2,
              transactionDate: DateTime(2026, 8, 16),
            ),
          );

      final row = await db.select(db.transactionsTable).getSingle();

      expect(Money.fromStorage(row.amount), 10235000.0);
    });

    test('bản ghi mới mặc định là đã đồng bộ và chưa xoá', () async {
      await db
          .into(db.walletsTable)
          .insert(
            WalletsTableCompanion.insert(walletId: 'w-1', name: 'Ví chính'),
          );

      final row = await db.select(db.walletsTable).getSingle();

      expect(
        row.isSynced,
        isTrue,
        reason: 'dữ liệu tải từ server thì đã đồng bộ sẵn',
      );
      expect(row.isDeleted, isFalse);
      expect(row.remoteUpdatedAt, isNull);
    });

    test('cùng một id không được chèn hai lần', () async {
      Future<void> insert() => db
          .into(db.categoriesTable)
          .insert(
            CategoriesTableCompanion.insert(
              categoryId: 'cat-1',
              name: 'Ăn uống',
              type: 2,
            ),
          );

      await insert();

      expect(
        insert,
        throwsA(isA<SqliteException>()),
        reason: 'thiếu ràng buộc này thì mỗi lần đồng bộ lại nhân bản danh mục',
      );
    });

    test('ngân sách lưu được loại tiền riêng', () async {
      await db
          .into(db.budgetsTable)
          .insert(
            BudgetsTableCompanion.insert(
              budgetId: 'b-1',
              name: 'Đi lại',
              amount: Money.toStorage(40),
              currency: const Value('USD'),
              startDate: DateTime.utc(2026, 8, 1),
              endDate: DateTime.utc(2026, 8, 31),
            ),
          );

      final row = await db.select(db.budgetsTable).getSingle();

      expect(row.currency, 'USD');
      expect(Money.fromStorage(row.amount), 40.0);
    });
  });
}

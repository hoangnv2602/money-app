import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/errors/app_exception.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/features/category/data/datasources/category_local_datasource.dart';
import 'package:money_app/features/home/data/datasources/home_local_datasource.dart';
import 'package:money_app/features/home/data/datasources/home_remote_datasource.dart';
import 'package:money_app/features/home/data/repositories/home_repository_impl.dart';
import 'package:money_app/features/home/domain/entities/home_overview.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_local_datasource.dart';

class _Failing implements HomeRemoteDataSource {
  final AppException error;
  _Failing(this.error);
  @override
  Future<HomeOverview> getOverview({int? month, int? year}) async => throw error;
}

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 8, 20, 12);
  var synced = false;

  HomeRepositoryImpl repository([AppException? error]) => HomeRepositoryImpl(
        _Failing(error ?? const AppException('Mất mạng', isOffline: true)),
        HomeLocalDataSource(
          FinanceService(FinanceLocalDataSourceImpl(db), db, clock: () => now),
          WalletLocalDataSourceImpl(db),
          TransactionLocalDataSourceImpl(db),
          CategoryLocalDataSourceImpl(db),
          clock: () => now,
        ),
        () async => synced,
      );

  Future<void> wallet(String id, String currency,
          {bool isDefault = false, bool excluded = false}) =>
      db.into(db.walletsTable).insert(WalletsTableCompanion.insert(
            walletId: id,
            name: 'Ví $id',
            currency: Value(currency),
            isDefault: Value(isDefault),
            excludeFromTotal: Value(excluded),
          ));

  var next = 0;
  Future<void> tx(String wallet, int type, int amount, DateTime date, {String category = 'c'}) =>
      db.into(db.transactionsTable).insert(TransactionsTableCompanion.insert(
            transactionId: 't${next++}',
            walletId: wallet,
            categoryId: Value(category),
            description: 'x',
            amount: amount * 100,
            transactionType: type,
            transactionDate: date,
          ));

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    synced = false;
  });
  tearDown(() => db.close());

  test('mất mạng vẫn có tổng quan, không trộn loại tiền và không tính khoản tương lai', () async {
    await wallet('vnd', 'VND', isDefault: true);
    await wallet('usd', 'USD');
    await wallet('save', 'VND', excluded: true);
    await db.into(db.categoriesTable).insert(
        CategoriesTableCompanion.insert(categoryId: 'c', name: 'Ăn uống', type: 2));

    await tx('vnd', 1, 1000, DateTime(2026, 8, 1));
    await tx('vnd', 2, 300, DateTime(2026, 8, 5));
    await tx('usd', 2, 40, DateTime(2026, 8, 6));
    await tx('vnd', 2, 500, DateTime(2026, 8, 25));
    await tx('vnd', 2, 200, DateTime(2026, 7, 31, 23, 59));
    await tx('vnd', 6, 70, DateTime(2026, 8, 7));

    final result = await repository().getOverview();

    expect((result.month, result.currency), (8, 'VND'));
    expect((result.totalIncome, result.totalExpense), (1000, 370));
    expect(result.previousMonthExpense, 200);
    expect(result.averageDailyExpense, 370 / 20);
    expect(result.topSpending.single.amount, 370);
    expect(result.topSpending.single.percent, 100);
    expect(result.recentTransactions, hasLength(5));
    expect(result.recentTransactions.first.categoryName, 'Ăn uống');
    expect(result.balances.map((b) => (b.currency, b.total)), [('USD', -40), ('VND', -70 + 1000 - 300 - 200)]);
    expect(result.excludedWalletCount, 1);
  });

  test('danh mục chi nhiều nhất gộp danh mục con vào danh mục cha', () async {
    await wallet('vnd', 'VND', isDefault: true);
    for (final (id, name, parent) in [('c', 'Ăn uống', null), ('con', 'Đi chợ', 'c'), ('xe', 'Đi lại', null)]) {
      await db.into(db.categoriesTable).insert(CategoriesTableCompanion.insert(
          categoryId: id, name: name, type: 2, parentCategoryId: Value(parent)));
    }
    await tx('vnd', 2, 100, DateTime(2026, 8, 5));
    await tx('vnd', 2, 200, DateTime(2026, 8, 6), category: 'con');
    await tx('vnd', 2, 250, DateTime(2026, 8, 7), category: 'xe');

    final result = await repository().getOverview();

    expect(result.topSpending.map((c) => (c.categoryName, c.amount)), [('Ăn uống', 300), ('Đi lại', 250)]);
  });

  test('máy chưa có dữ liệu, hoặc server báo lỗi thật, thì vẫn là lỗi', () async {
    await expectLater(repository().getOverview(), throwsA(isA<AppException>()));

    await wallet('vnd', 'VND');
    await expectLater(repository(const AppException('Hỏng', statusCode: 500)).getOverview(),
        throwsA(isA<AppException>()));
  });

  test('đã tải đủ dữ liệu thì tính tại máy, không hỏi server', () async {
    synced = true;
    await wallet('vnd', 'VND', isDefault: true);
    await tx('vnd', 1, 1000, DateTime(2026, 8, 1));

    // Server mà được hỏi thì lỗi 500 này sẽ nổi lên.
    final result =
        await repository(const AppException('Hỏng', statusCode: 500)).getOverview();

    expect(result.totalIncome, 1000);
  });
}

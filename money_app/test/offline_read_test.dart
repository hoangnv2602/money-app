import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/sync/offline_writer.dart';
import 'package:money_app/core/sync/record_cache.dart';
import 'package:money_app/core/finance/finance_local_datasource.dart';
import 'package:money_app/core/finance/finance_service.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_local_datasource.dart';
import 'package:money_app/features/transaction/data/datasources/transaction_remote_datasource.dart';
import 'package:money_app/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:money_app/features/transaction/domain/entities/transaction.dart';
import 'package:money_app/features/transaction/domain/entities/transaction_totals.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:money_app/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:money_app/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:money_app/features/budget/data/datasources/budget_local_datasource.dart';
import 'package:money_app/features/budget/data/datasources/budget_remote_datasource.dart';
import 'package:money_app/features/budget/data/repositories/budget_repository_impl.dart';
import 'package:money_app/features/budget/domain/entities/budget.dart';
import 'package:money_app/features/category/data/datasources/category_local_datasource.dart';
import 'package:money_app/features/category/data/datasources/category_remote_datasource.dart';
import 'package:money_app/features/category/data/repositories/category_repository_impl.dart';
import 'package:money_app/features/category/domain/entities/category.dart';
import 'package:money_app/features/category/domain/entities/category_group.dart';
import 'package:money_app/features/category/domain/requests/create_category_request.dart';
import 'package:money_app/features/category/domain/requests/update_category_request.dart';
import 'package:money_app/features/wallet/domain/entities/wallet.dart';
import 'package:money_app/features/transaction/domain/requests/create_transaction_request.dart';
import 'package:money_app/features/transaction/domain/requests/create_transfer_request.dart';
import 'package:money_app/features/wallet/domain/requests/update_wallet_request.dart';
import 'package:money_app/features/budget/domain/requests/update_budget_request.dart';
import 'package:money_app/features/transaction/domain/requests/update_transaction_request.dart';
import 'package:money_app/features/wallet/domain/requests/create_wallet_request.dart';
import 'package:money_app/features/budget/domain/requests/create_budget_request.dart';

/// Mạng chết hoàn toàn — mọi lời gọi đều ném lỗi.
class _OfflineException implements Exception {
  @override
  String toString() => 'Không có mạng';
}

class _OfflineTransactionRemote implements TransactionRemoteDataSource {
  @override
  Future<List<Transaction>> getTransactions({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int pageSize = 50,
  }) async => throw _OfflineException();

  @override
  Future<TransactionTotals> getTotals({
    String? walletId,
    DateTime? startDate,
    DateTime? endDate,
  }) async => throw _OfflineException();

  @override
  Future<Transaction> getTransaction(String id) async =>
      throw _OfflineException();
  @override
  Future<Transaction> createTransaction(CreateTransactionRequest request) async => throw _OfflineException();
  @override
  Future<List<Transaction>> createTransfer(CreateTransferRequest request) async => throw _OfflineException();
  @override
  Future<Transaction> updateTransaction(
    String id,
    UpdateTransactionRequest request,
  ) async => throw _OfflineException();
  @override
  Future<void> deleteTransaction(String id) async => throw _OfflineException();
}

class _OfflineWalletRemote implements WalletRemoteDataSource {
  @override
  Future<List<Wallet>> getWallets() async => throw _OfflineException();
  @override
  Future<Wallet> getWallet(String id) async => throw _OfflineException();
  @override
  Future<Wallet> createWallet(CreateWalletRequest request) async => throw _OfflineException();
  @override
  Future<Wallet> updateWallet(String id, UpdateWalletRequest request) async =>
      throw _OfflineException();
  @override
  Future<void> deleteWallet(String id) async => throw _OfflineException();
}

class _OfflineBudgetRemote implements BudgetRemoteDataSource {
  @override
  Future<List<Budget>> getBudgets({
    String? walletId,
  }) async => throw _OfflineException();
  @override
  Future<Budget> getBudget(String id) async => throw _OfflineException();
  @override
  Future<Budget> createBudget(CreateBudgetRequest request) async => throw _OfflineException();
  @override
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request) async =>
      throw _OfflineException();
  @override
  Future<void> deleteBudget(String id) async => throw _OfflineException();
}

class _OfflineCategoryRemote implements CategoryRemoteDataSource {
  @override
  Future<void> mergeCategory(String id, String targetId) => throw UnimplementedError();

  @override
  Future<List<Category>> getCategories() async => throw _OfflineException();
  @override
  Future<List<CategoryGroup>> getCategoryGroups() async => throw _OfflineException();
  @override
  Future<Category> createCategory(CreateCategoryRequest request) async => throw _OfflineException();
  @override
  Future<Category> updateCategory(String id, UpdateCategoryRequest request) async =>
      throw _OfflineException();
  @override
  Future<void> deleteCategory(String id) async => throw _OfflineException();
}

/// Mất mạng hoàn toàn nhưng dữ liệu đã nằm sẵn trong máy: app phải hiện đủ số, và số
/// đó phải bằng đúng số API từng trả về.
void main() {
  late AppDatabase db;
  late Map<String, dynamic> snapshot;
  late TransactionRepositoryImpl transactions;
  late WalletRepositoryImpl wallets;
  late BudgetRepositoryImpl budgets;
  late CategoryRepositoryImpl categories;
  late DateTime capturedAt;

  setUpAll(() {
    snapshot =
        jsonDecode(File('test/fixtures/api_snapshot.json').readAsStringSync())
            as Map<String, dynamic>;
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());

    final walletLocal = WalletLocalDataSourceImpl(db);
    final txnLocal = TransactionLocalDataSourceImpl(db);
    capturedAt = DateTime.parse(snapshot['_capturedAt'] as String).toUtc();

    // Mốc "bây giờ" cố định theo lúc chụp: số đã tiêu bỏ qua khoản ghi cho tương lai,
    // dùng giờ thật thì test tự đỏ khi những ngày đó trôi qua.
    final finance = FinanceService(
      FinanceLocalDataSourceImpl(db),
      db,
      clock: () => capturedAt,
    );

    // Đổ đúng dữ liệu người dùng đã đồng bộ về trước khi mất mạng.
    await walletLocal.saveWallets([
      for (final w in snapshot['wallets'] as List)
        Wallet(
          id: (w as Map<String, dynamic>)['id'] as String,
          customerId: w['customerId'] as String? ?? 'c1',
          name: w['name'] as String,
          balance: (w['balance'] as num).toDouble(),
          initialBalance: (w['initialBalance'] as num).toDouble(),
          currency: w['currency'] as String,
          isDefault: w['isDefault'] as bool? ?? false,
        ),
    ]);

    await txnLocal.saveTransactions([
      for (final t in snapshot['transactions'] as List)
        Transaction(
          id: (t as Map<String, dynamic>)['id'] as String,
          walletId: t['walletId'] as String,
          categoryId: t['categoryId'] as String?,
          description: t['description'] as String,
          amount: (t['amount'] as num).toDouble(),
          type: TransactionTypeExtension.fromValue(t['transactionType'] as int),
          transactionDate: DateTime.parse(
            t['transactionDate'] as String,
          ).toUtc(),
          excludeFromReport: t['excludeFromReport'] as bool? ?? false,
          createdAt: DateTime.parse(t['transactionDate'] as String).toUtc(),
        ),
    ]);

    transactions = TransactionRepositoryImpl(
      remoteDataSource: _OfflineTransactionRemote(),
      localDataSource: txnLocal,
      financeService: finance,
      outbox: SyncDao(db),
    );

    wallets = WalletRepositoryImpl(
      remoteDataSource: _OfflineWalletRemote(),
      localDataSource: walletLocal,
      financeService: finance,
      outbox: SyncDao(db),
    );

    final budgetLocal = BudgetLocalDataSourceImpl(db);
    await budgetLocal.saveBudgets([
      for (final b in snapshot['budgets'] as List)
        Budget.fromJson(b as Map<String, dynamic>),
    ]);

    budgets = BudgetRepositoryImpl(
      _OfflineBudgetRemote(),
      budgetLocal,
      finance,
      SyncDao(db),
    );

    final categoryLocal = CategoryLocalDataSourceImpl(db);
    await categoryLocal.saveCategories(const [
      Category(
        id: 'c-1',
        name: 'Ăn uống',
        icon: 'restaurant',
        color: '#FF6B6B',
        type: 2,
      ),
      Category(
        id: 'c-2',
        name: 'Lương',
        icon: 'work',
        color: '#22C55E',
        type: 1,
      ),
    ]);

    categories = CategoryRepositoryImpl(
      _OfflineCategoryRemote(),
      categoryLocal,
      OfflineWriter(SyncDao(db), () async {}),
      RecordCache(db, SyncDao(db)),
      () async {},
    );
  });

  tearDown(() => db.close());

  test('mất mạng vẫn đọc được sổ giao dịch', () async {
    final result = await transactions.getTransactions();

    expect(result, hasLength((snapshot['transactions'] as List).length));
  });

  test('mất mạng vẫn có tổng thu/chi, và bằng đúng số API từng trả', () async {
    final expected =
        (snapshot['totals'] as Map<String, dynamic>)['all_time|all']
            as Map<String, dynamic>;

    final totals = await transactions.getTotals();

    expect(totals.income, (expected['totalIncome'] as num).toDouble());
    expect(totals.expense, (expected['totalExpense'] as num).toDouble());
    expect(totals.count, expected['transactionCount'] as int);
    expect(totals.currency, expected['currency'] as String);
  });

  test('mất mạng vẫn ra đúng tổng của một kỳ và một ví', () async {
    final key = (snapshot['totals'] as Map<String, dynamic>).keys.firstWhere(
      (k) => k.startsWith('thang_8|') && !k.endsWith('|all'),
    );
    final walletId = key.split('|')[1];
    final expected =
        (snapshot['totals'] as Map<String, dynamic>)[key]
            as Map<String, dynamic>;

    final totals = await transactions.getTotals(
      walletId: walletId,
      startDate: DateTime.parse('2026-08-01T00:00:00Z').toUtc(),
      endDate: DateTime.parse('2026-08-31T23:59:59Z').toUtc(),
    );

    expect(totals.income, (expected['totalIncome'] as num).toDouble());
    expect(totals.expense, (expected['totalExpense'] as num).toDouble());
  });

  test('số dư ví là số tính tại máy, không phải số server gửi kèm', () async {
    final result = await wallets.getWallets();

    for (final wallet in result) {
      final fromApi =
          (snapshot['wallets'] as List).firstWhere(
                (w) => (w as Map<String, dynamic>)['id'] == wallet.id,
              )
              as Map<String, dynamic>;

      expect(
        wallet.balance,
        (fromApi['balance'] as num).toDouble(),
        reason: 'ví "${wallet.name}" lệch',
      );
    }
  });

  test(
    'thêm giao dịch vào máy là số dư đổi theo ngay, không cần server',
    () async {
      final before = (await wallets.getWallets()).firstWhere(
        (w) => w.currency == 'VND',
      );

      await TransactionLocalDataSourceImpl(db).saveTransaction(
        Transaction(
          id: 'tx-offline',
          walletId: before.id,
          description: 'Ghi lúc không có mạng',
          amount: 500000,
          type: TransactionType.expense,
          transactionDate: capturedAt,
          createdAt: capturedAt,
        ),
      );

      final after = (await wallets.getWallets()).firstWhere(
        (w) => w.id == before.id,
      );

      expect(
        after.balance,
        before.balance - 500000,
        reason:
            'đây là lý do số dư phải tính ra chứ không lấy con số server gửi',
      );
    },
  );

  test(
    'máy trống mà mạng cũng hỏng thì báo lỗi, không giả vờ là chưa có dữ liệu',
    () async {
      await db.delete(db.transactionsTable).go();
      await db.delete(db.walletsTable).go();

      expect(transactions.getTransactions(), throwsA(isA<_OfflineException>()));
      expect(wallets.getWallets(), throwsA(isA<_OfflineException>()));
    },
  );

  test('đã đồng bộ rồi thì trống là trống thật, không gọi mạng', () async {
    await db.delete(db.transactionsTable).go();
    await db.delete(db.budgetsTable).go();
    await expectLater(budgets.getBudgets(), throwsA(isA<_OfflineException>()));

    await SyncDao(db).updateSyncMetadata(
      entityType: SyncDao.allData,
      lastSyncedAt: DateTime.now(),
      itemsSynced: 0,
      lastSyncStatus: 'success',
    );

    expect(await transactions.getTransactions(), isEmpty);
    expect(await budgets.getBudgets(), isEmpty);
    expect(await budgets.getBudgetsInRange(DateTime(2026), DateTime(2027)), isEmpty);
  });

  test(
    'mất mạng vẫn có ngân sách, số đã tiêu bằng đúng số API từng trả',
    () async {
      // Ngân sách danh mục cha gồm cả danh mục con, nên máy phải biết cây danh mục.
      await CategoryLocalDataSourceImpl(db).saveCategories([
        for (final c in snapshot['categories'] as List)
          Category.fromJson(c as Map<String, dynamic>),
      ]);

      final result = await budgets.getBudgets();

      expect(result, hasLength((snapshot['budgets'] as List).length));

      for (final budget in result) {
        final fromApi =
            (snapshot['budgets'] as List).firstWhere(
                  (b) => (b as Map<String, dynamic>)['id'] == budget.id,
                )
                as Map<String, dynamic>;

        expect(
          budget.spentAmount,
          (fromApi['spentAmount'] as num).toDouble(),
          reason: 'ngân sách "${budget.name}" (${budget.currency}) lệch',
        );
        expect(
          budget.remainingAmount,
          (fromApi['remainingAmount'] as num).toDouble(),
        );
      }
    },
  );

  test('ghi thêm một khoản chi là ngân sách trừ theo ngay', () async {
    final before = (await budgets.getBudgets()).firstWhere(
      (b) =>
          b.currency == 'VND' &&
          b.categoryId != null &&
          // Bộ mẫu có cả ngân sách của kỳ trước và kỳ sau; khoản chi hôm nay không rơi vào đó.
          !b.startDate.isAfter(capturedAt) &&
          !b.endDate.isBefore(DateUtils.dateOnly(capturedAt.toLocal())),
    );

    await TransactionLocalDataSourceImpl(db).saveTransaction(
      Transaction(
        id: 'tx-offline-budget',
        walletId:
            (snapshot['wallets'] as List).firstWhere(
                  (w) => (w as Map<String, dynamic>)['currency'] == 'VND',
                )['id']
                as String,
        categoryId: before.categoryId,
        description: 'Chi lúc không có mạng',
        amount: 100000,
        type: TransactionType.expense,
        transactionDate: capturedAt.subtract(const Duration(hours: 1)),
        createdAt: capturedAt,
      ),
    );

    final after = (await budgets.getBudgets()).firstWhere(
      (b) => b.id == before.id,
    );

    expect(
      after.spentAmount,
      before.spentAmount + 100000,
      reason: 'số đã tiêu phải tính lại từ giao dịch, không lấy số server gửi',
    );
  });

  test(
    'mất mạng vẫn có danh mục thật, không rơi về danh sách viết cứng',
    () async {
      final result = await categories.getCategories();

      expect(result.map((c) => c.name), containsAll(['Ăn uống', 'Lương']));
      expect(
        result.map((c) => c.id),
        isNot(contains('1')),
        reason:
            'id viết cứng 1-8 từng khiến mọi lời gọi tạo giao dịch trả về 400',
      );
    },
  );
}

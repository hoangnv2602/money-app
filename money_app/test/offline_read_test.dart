import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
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
import 'package:money_app/features/wallet/domain/entities/wallet.dart';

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
  Future<Transaction> createTransaction({
    required String walletId,
    required String categoryId,
    required String description,
    required double amount,
    required int transactionType,
    required DateTime transactionDate,
    String? note,
  }) async => throw _OfflineException();
  @override
  Future<void> createTransfer({
    required String fromWalletId,
    required String toWalletId,
    required double amount,
    double? receivedAmount,
    required DateTime transactionDate,
    String? description,
    String? note,
  }) async => throw _OfflineException();
  @override
  Future<Transaction> updateTransaction(
    String id,
    Map<String, dynamic> data,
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
  Future<Wallet> createWallet({
    required String name,
    required String currency,
    required int walletType,
    String? bankName,
    double initialBalance = 0,
    String color = '#2563EB',
    bool isDefault = false,
    bool excludeFromTotal = false,
  }) async => throw _OfflineException();
  @override
  Future<Wallet> updateWallet(String id, Map<String, dynamic> data) async =>
      throw _OfflineException();
  @override
  Future<void> deleteWallet(String id) async => throw _OfflineException();
}

class _OfflineBudgetRemote implements BudgetRemoteDataSource {
  @override
  Future<List<Budget>> getBudgets({
    int? month,
    int? year,
    String? walletId,
  }) async => throw _OfflineException();
  @override
  Future<Budget> getBudget(String id) async => throw _OfflineException();
  @override
  Future<Budget> createBudget({
    required String name,
    required double amount,
    required int month,
    required int year,
    String? categoryId,
    String? walletId,
  }) async => throw _OfflineException();
  @override
  Future<Budget> updateBudget(String id, Map<String, dynamic> data) async =>
      throw _OfflineException();
  @override
  Future<void> deleteBudget(String id) async => throw _OfflineException();
}

class _OfflineCategoryRemote implements CategoryRemoteDataSource {
  @override
  Future<List<Category>> getCategories() async => throw _OfflineException();
  @override
  Future<Category> createCategory(Category category) async =>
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
        Budget(
          id: (b as Map<String, dynamic>)['id'] as String,
          walletId: b['walletId'] as String?,
          name: b['name'] as String,
          currency: b['currency'] as String,
          amount: (b['amount'] as num).toDouble(),
          spentAmount: 0,
          month: b['month'] as int,
          year: b['year'] as int,
          categoryId: b['categoryId'] as String?,
          createdAt: DateTime(2026, 8, 1),
        ),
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
          transactionDate: DateTime.now().toUtc(),
          createdAt: DateTime.now().toUtc(),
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

  test(
    'mất mạng vẫn có ngân sách, số đã tiêu bằng đúng số API từng trả',
    () async {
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
      (b) => b.currency == 'VND' && b.categoryId != null,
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

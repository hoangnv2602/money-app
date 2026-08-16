import 'dart:async';

import '../../../../core/finance/finance_service.dart';
import '../../domain/entities/budget.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';
import '../datasources/budget_remote_datasource.dart';

/// Đọc từ máy trước, gọi mạng sau.
///
/// Số đã tiêu **không** lấy từ server mà tính lại từ bảng giao dịch trong máy: ghi thêm
/// một khoản chi lúc không có mạng mà vẫn hiện số cũ thì thanh tiến độ nói dối.
class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetRemoteDataSource _remoteDataSource;
  final BudgetLocalDataSource _localDataSource;
  final FinanceService _financeService;

  BudgetRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._financeService,
  );

  @override
  Future<List<Budget>> getBudgets({
    int? month,
    int? year,
    String? walletId,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) {
      await _refresh(month: month, year: year, walletId: walletId);
    }

    final cached = await _localDataSource.getBudgets(
      month: month,
      year: year,
      walletId: walletId,
    );

    if (cached.isNotEmpty) {
      if (!forceRefresh) {
        unawaited(
          _refreshQuietly(month: month, year: year, walletId: walletId),
        );
      }

      return _withSpent(cached);
    }

    await _refresh(month: month, year: year, walletId: walletId);

    return _withSpent(
      await _localDataSource.getBudgets(
        month: month,
        year: year,
        walletId: walletId,
      ),
    );
  }

  Future<List<Budget>> _withSpent(List<Budget> budgets) async {
    final result = <Budget>[];

    for (final budget in budgets) {
      final spent = await _financeService.spent(
        month: budget.month,
        year: budget.year,
        currency: budget.currency,
        walletId: budget.walletId,
        categoryId: budget.categoryId,
      );

      result.add(budget.withSpent(spent));
    }

    return result;
  }

  Future<void> _refresh({int? month, int? year, String? walletId}) async {
    final budgets = await _remoteDataSource.getBudgets(
      month: month,
      year: year,
      walletId: walletId,
    );

    await _localDataSource.saveBudgets(budgets);
  }

  Future<void> _refreshQuietly({
    int? month,
    int? year,
    String? walletId,
  }) async {
    try {
      await _refresh(month: month, year: year, walletId: walletId);
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }

  @override
  Future<Budget> getBudget(String id) async {
    try {
      final budget = await _remoteDataSource.getBudget(id);
      await _localDataSource.saveBudgets([budget]);
      return (await _withSpent([budget])).first;
    } catch (e) {
      final cached = await _localDataSource.getBudget(id);
      if (cached == null) rethrow;

      return (await _withSpent([cached])).first;
    }
  }

  @override
  Future<Budget> createBudget(Map<String, dynamic> data) async {
    final budget = await _remoteDataSource.createBudget(
      name: data['name'] as String,
      amount: (data['amount'] as num).toDouble(),
      month: data['month'] as int,
      year: data['year'] as int,
      categoryId: data['categoryId'] as String?,
      walletId: data['walletId'] as String?,
    );

    await _localDataSource.saveBudgets([budget]);
    return budget;
  }

  @override
  Future<Budget> updateBudget(String id, Map<String, dynamic> data) async {
    final budget = await _remoteDataSource.updateBudget(id, data);
    await _localDataSource.saveBudgets([budget]);
    return budget;
  }

  @override
  Future<void> deleteBudget(String id) async {
    await _remoteDataSource.deleteBudget(id);
    await _localDataSource.deleteBudget(id);
  }
}

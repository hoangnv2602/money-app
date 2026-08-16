import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/finance/finance_service.dart';
import '../../../../core/sync/dao/sync_dao.dart';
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
  final SyncDao _outbox;

  /// Gọi sau khi xếp hàng xong, để thử gửi ngay nếu đang có mạng.
  final Future<void> Function()? onQueued;

  final Uuid _uuid = const Uuid();

  BudgetRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._financeService,
    this._outbox, {
    this.onQueued,
  });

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

    // Không gọi mạng ở đây. Trước đây mỗi lượt đọc bắn thêm một lượt làm mới nền,
    // mà lượt làm mới ghi xuống SQLite lại bắn sự kiện đổi dữ liệu -> màn hình đọc lại
    // -> làm mới lần nữa: vòng lặp vô tận. Kéo dữ liệu về nay là việc của SyncEngine,
    // đọc chỉ là đọc.
    if (cached.isNotEmpty) {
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
    final id = data['id'] as String? ?? _uuid.v4();

    final budget = Budget(
      id: id,
      walletId: data['walletId'] as String?,
      name: data['name'] as String,
      currency: data['currency'] as String? ?? 'VND',
      amount: (data['amount'] as num).toDouble(),
      spentAmount: 0,
      month: data['month'] as int,
      year: data['year'] as int,
      categoryId: data['categoryId'] as String?,
      createdAt: DateTime.now(),
    );

    await _localDataSource.saveBudgets([budget], isSynced: false);

    await _outbox.queueForSync(
      entityType: 'budget',
      entityId: id,
      actionType: SyncActionType.create,
      payload: {
        'id': id,
        'name': budget.name,
        'amount': budget.amount,
        'month': budget.month,
        'year': budget.year,
        'categoryId': budget.categoryId,
        'walletId': budget.walletId,
      },
    );

    unawaited(_flushQuietly());
    return budget;
  }

  Future<void> _flushQuietly() async {
    try {
      await onQueued?.call();
    } catch (_) {
      // Không có mạng là chuyện bình thường ở app offline-first.
    }
  }

  @override
  Future<Budget> updateBudget(String id, Map<String, dynamic> data) async {
    final budget = await _remoteDataSource.updateBudget(id, data);
    await _localDataSource.saveBudgets([budget]);
    return budget;
  }

  @override
  Future<void> deleteBudget(String id) async {
    await _localDataSource.deleteBudget(id);

    await _outbox.queueForSync(
      entityType: 'budget',
      entityId: id,
      actionType: SyncActionType.delete,
      payload: const {},
    );

    unawaited(_flushQuietly());
  }
}

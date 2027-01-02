import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/finance/finance_service.dart';
import '../../../../core/sync/dao/sync_dao.dart';
import '../../../../core/sync/offline_writer.dart';
import '../../../../core/utils/calendar_date.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_period_calculator.dart';
import '../../domain/entities/budget_projection.dart';
import '../../domain/requests/create_budget_request.dart';
import '../../domain/requests/update_budget_request.dart';
import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_datasource.dart';
import '../datasources/budget_remote_datasource.dart';
import '../../../../core/locale/app_text.dart';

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

  late final OfflineWriter _writer = OfflineWriter(_outbox, () async => onQueued?.call());

  BudgetRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._financeService,
    this._outbox, {
    this.onQueued,
  });

  @override
  Future<List<Budget>> getBudgets({
    String? walletId,
    bool forceRefresh = false,
  }) async {
    if (forceRefresh) {
      await _refresh(walletId: walletId);
    }

    final cached = await _localDataSource.getBudgets(walletId: walletId);

    // Không gọi mạng ở đây. Trước đây mỗi lượt đọc bắn thêm một lượt làm mới nền,
    // mà lượt làm mới ghi xuống SQLite lại bắn sự kiện đổi dữ liệu -> màn hình đọc lại
    // -> làm mới lần nữa: vòng lặp vô tận. Kéo dữ liệu về nay là việc của SyncEngine,
    // đọc chỉ là đọc.
    if (cached.isNotEmpty || await _outbox.hasSynced()) {
      return _withSpent(cached);
    }

    await _refresh(walletId: walletId);

    return _withSpent(await _localDataSource.getBudgets(walletId: walletId));
  }

  @override
  Future<List<Budget>> getBudgetsInRange(DateTime from, DateTime to) async {
    var all = await _localDataSource.getBudgets();
    if (all.isEmpty && !await _outbox.hasSynced()) {
      await _refresh();
      all = await _localDataSource.getBudgets();
    }

    // Lọc trước rồi mới cộng: mỗi ngân sách là một lượt cộng giao dịch, mà ngân sách lặp
    // lại theo tuần để lại hàng trăm kỳ cũ.
    return _withSpent(BudgetProjection.inRange(all, from, to));
  }

  @override
  Future<List<Budget>> getFinishedBudgets(DateTime today) async {
    final all = await _localDataSource.getBudgets();
    return _withSpent(
      all.where((b) => CalendarDate.daysBetween(b.endDate, today) > 0).toList()
        ..sort((a, b) => b.endDate.compareTo(a.endDate)),
    );
  }

  /// [all] là nơi tìm ngân sách anh em của ngân sách "còn lại"; bỏ trống khi [budgets] đã đủ.
  Future<List<Budget>> _withSpent(List<Budget> budgets, {List<Budget>? all}) async {
    if (budgets.isEmpty) return budgets;

    final parents = await _financeService.categoryParents();
    final spent = await _financeService.spentReader(
      from: budgets.map((b) => b.startDate).reduce((a, b) => a.isBefore(b) ? a : b),
      to: budgets.map((b) => b.endDate).reduce((a, b) => a.isAfter(b) ? a : b),
    );

    return [
      for (final budget in budgets)
        () {
          final elsewhere = budget.isRemaining
              ? _budgetedElsewhere(budget, all ?? budgets)
              : const <String>{};
          return budget.withSpent(
            spent(
              startDate: budget.startDate,
              endDate: budget.endDate,
              currency: budget.currency,
              walletId: budget.walletId,
              categoryIds: budget.categoryIds,
              exceptCategoryIds: elsewhere,
            ),
            categoryParents: {
              for (final id in budget.categoryIds) id: ?parents[id],
            },
            budgetedElsewhere: elsewhere,
          );
        }(),
    ];
  }

  /// Trùng với `TransactionRepository.BudgetedCategoryIdsAsync` bên api/: chỉ kể ngân sách có
  /// đúng hai mốc ngày này.
  static Set<String> _budgetedElsewhere(Budget budget, List<Budget> all) => {
        for (final b in all)
          if (b.walletId == budget.walletId &&
              b.currency == budget.currency &&
              CalendarDate.daysBetween(b.startDate, budget.startDate) == 0 &&
              CalendarDate.daysBetween(b.endDate, budget.endDate) == 0)
            ...b.categoryIds,
      };

  Future<void> _refresh({String? walletId}) async {
    final budgets = await _remoteDataSource.getBudgets(walletId: walletId);
    await _localDataSource.saveBudgets(budgets);
  }

  @override
  Future<Budget> getBudget(String id) async {
    try {
      final budget = await _remoteDataSource.getBudget(id);
      await _localDataSource.saveBudgets([budget]);
      return (await _withSpent([budget], all: await _localDataSource.getBudgets())).first;
    } catch (e) {
      final cached = await _localDataSource.getBudget(id);
      if (cached == null) rethrow;

      return (await _withSpent([cached], all: await _localDataSource.getBudgets())).first;
    }
  }

  @override
  Future<Budget> createBudget(CreateBudgetRequest request) async {
    // Id sinh tại máy: ngân sách phải tồn tại đầy đủ trong SQLite trước khi server
    // biết tới nó, và gửi lại cùng id thì server trả về chính bản ghi đó.
    final currency = request.currency ?? await _financeService.resolveCurrency(request.walletId);
    final withId = request.withIdentity(request.id ?? _uuid.v4(), currency);

    // Ngân sách tạo lúc offline phải có sẵn StartDate/EndDate để hiện ngay trên máy —
    // server mới là nơi căn kỳ theo lịch (referenceDate) một cách chính thức, nên ở
    // đây tự tính lại y hệt logic đó (xem BudgetPeriodCalculator).
    final (start, end) = BudgetPeriodCalculator.compute(
      withId.periodType,
      referenceDate: withId.referenceDate,
      startDate: withId.startDate,
      endDate: withId.endDate,
      monthStartDay: withId.monthStartDay,
    );

    final budget = Budget(
      id: withId.id!,
      walletId: withId.walletId,
      name: withId.name,
      currency: withId.currency!,
      amount: withId.amount,
      spentAmount: 0,
      periodType: withId.periodType,
      startDate: start,
      endDate: end,
      isRecurring: withId.isRecurring,
      categoryId: withId.categoryId,
      extraCategoryIds: withId.extraCategoryIds,
      isRemaining: withId.isRemaining,
      createdAt: DateTime.now(),
    );

    await _localDataSource.saveBudgets([budget], isSynced: false);

    await _outbox.queueForSync(
      entityType: 'budget',
      entityId: budget.id,
      actionType: SyncActionType.create,
      payload: withId.toJson(),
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
  Future<Budget> updateBudget(String id, UpdateBudgetRequest request) => _writer.write(
        entityType: 'budget',
        entityId: id,
        action: SyncActionType.update,
        payload: request.toJson(),
        online: () async {
          final budget = await _remoteDataSource.updateBudget(id, request);
          await _localDataSource.saveBudgets([budget]);
          return budget;
        },
        offline: () async {
          final current = await _localDataSource.getBudget(id);
          if (current == null) throw AppException(appText.budgetNotFound);

          final updated = request.applyTo(current);
          await _localDataSource.saveBudgets([updated], isSynced: false);
          return (await _withSpent([updated], all: await _localDataSource.getBudgets())).first;
        },
      );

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

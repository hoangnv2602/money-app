import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/budget_period_type.dart';

abstract class BudgetLocalDataSource {
  Future<List<Budget>> getBudgets({String? walletId});
  Future<Budget?> getBudget(String id);
  /// [isSynced] false = ngân sách tạo tại máy, chưa đẩy lên được.
  Future<void> saveBudgets(List<Budget> budgets, {bool isSynced = true});
  Future<void> deleteBudget(String id);
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  final AppDatabase _database;

  BudgetLocalDataSourceImpl(this._database);

  @override
  Future<List<Budget>> getBudgets({String? walletId}) async {
    final query = _database.select(_database.budgetsTable)
      ..where((tbl) => tbl.isDeleted.equals(false));

    if (walletId != null) query.where((tbl) => tbl.walletId.equals(walletId));

    final rows = await query.get();
    return rows.map(_toBudget).toList();
  }

  @override
  Future<Budget?> getBudget(String id) async {
    final row =
        await (_database.select(_database.budgetsTable)
              ..where((tbl) => tbl.budgetId.equals(id))
              ..limit(1))
            .getSingleOrNull();

    return row == null ? null : _toBudget(row);
  }

  @override
  Future<void> saveBudgets(List<Budget> budgets, {bool isSynced = true}) async {
    await _database.batch((batch) {
      for (final budget in budgets) {
        final companion = _toCompanion(budget, isSynced: isSynced);

        batch.insert(
          _database.budgetsTable,
          companion,
          onConflict: DoUpdate(
            (_) => companion,
            target: [_database.budgetsTable.budgetId],
          ),
        );
      }
    });
  }

  @override
  Future<void> deleteBudget(String id) async {
    await (_database.delete(
      _database.budgetsTable,
    )..where((tbl) => tbl.budgetId.equals(id))).go();
  }

  /// Số đã tiêu để 0: nó không được lưu mà do repository tính lại từ bảng giao dịch.
  Budget _toBudget(BudgetsTableData row) {
    return Budget(
      id: row.budgetId,
      walletId: row.walletId,
      name: row.name,
      currency: row.currency,
      amount: Money.fromStorage(row.amount),
      spentAmount: 0,
      periodType: BudgetPeriodType.fromValue(row.periodType),
      startDate: row.startDate,
      endDate: row.endDate,
      isRecurring: row.isRecurring,
      categoryId: row.categoryId,
      extraCategoryIds: row.extraCategoryIds.split(',').where((id) => id.isNotEmpty).toList(),
      isRemaining: row.isRemaining,
      isActive: row.isActive,
      createdAt: row.createdAt,
    );
  }

  BudgetsTableCompanion _toCompanion(Budget budget, {bool isSynced = true}) {
    return BudgetsTableCompanion.insert(
      budgetId: budget.id,
      name: budget.name,
      walletId: Value(budget.walletId),
      categoryId: Value(budget.categoryId),
      extraCategoryIds: Value(budget.extraCategoryIds.join(',')),
      isRemaining: Value(budget.isRemaining),
      amount: Money.toStorage(budget.amount),
      currency: Value(budget.currency),
      periodType: Value(budget.periodType.value),
      startDate: budget.startDate,
      endDate: budget.endDate,
      isRecurring: Value(budget.isRecurring),
      isActive: Value(budget.isActive),
      createdAt: Value(budget.createdAt),
      isSynced: Value(isSynced),
    );
  }
}

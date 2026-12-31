import 'package:drift/drift.dart';

import '../database/app_database.dart';
import 'finance_calculator.dart';

/// Đọc dữ liệu thô từ SQLite cho [FinanceCalculator].
///
/// Loại tiền nằm ở bảng ví chứ không ở giao dịch, mà mọi phép cộng đều phải lọc theo nó
/// — nên ghép sẵn ở đây, thay vì để từng chỗ gọi tự nhớ mà ghép.
abstract class FinanceLocalDataSource {
  /// Toàn bộ giao dịch chưa xoá, kèm loại tiền của ví.
  ///
  /// Lấy hết chứ không lọc theo kỳ: số dư ví là tổng của **mọi** giao dịch từ trước tới
  /// nay, lọc theo tháng là ra số sai. Vài nghìn dòng đọc từ SQLite vẫn nhanh hơn nhiều
  /// so với một lượt gọi mạng.
  Future<List<TxnRow>> getRows();

  /// Số dư ban đầu của từng ví, theo id ví.
  Future<Map<String, int>> getInitialBalances();

  /// Id danh mục con → id danh mục cha.
  Future<Map<String, String>> getCategoryParents();

  /// Ngày của giao dịch cũ nhất; null khi chưa có giao dịch nào.
  ///
  /// Sổ giao dịch dùng mốc này để biết cần bao nhiêu tab tháng — dựng sẵn ba năm rồi
  /// để người dùng vuốt qua hàng chục tháng trống là vô nghĩa.
  Future<DateTime?> earliestTransactionDate();

  /// Bắn mỗi khi bảng giao dịch hoặc bảng ví đổi.
  ///
  /// Cần để màn hình biết mà vẽ lại khi lượt đồng bộ nền vừa ghi dữ liệu mới xuống —
  /// nếu không, người dùng phải rời màn rồi quay lại mới thấy số mới.
  Stream<void> watchChanges();
}

class FinanceLocalDataSourceImpl implements FinanceLocalDataSource {
  final AppDatabase _database;

  FinanceLocalDataSourceImpl(this._database);

  @override
  Future<List<TxnRow>> getRows() async {
    final txn = _database.transactionsTable;
    final wallet = _database.walletsTable;

    final query = _database.select(txn).join([
      innerJoin(wallet, wallet.walletId.equalsExp(txn.walletId)),
    ])..where(txn.isDeleted.equals(false) & wallet.isDeleted.equals(false));

    final rows = await query.get();

    return [
      for (final row in rows)
        TxnRow(
          walletId: row.readTable(txn).walletId,
          categoryId: row.readTable(txn).categoryId,
          amount: row.readTable(txn).amount,
          type: row.readTable(txn).transactionType,
          date: row.readTable(txn).transactionDate,
          counterparty: row.readTable(txn).counterparty,
          dueDate: row.readTable(txn).dueDate,
          excludeFromReport: row.readTable(txn).excludeFromReport,
          eventId: row.readTable(txn).eventId,
          createdByName: row.readTable(txn).createdByName,
          currency: row.readTable(wallet).currency,
          isShared: row.readTable(wallet).sharePermission != null,
        ),
    ];
  }

  @override
  Future<Map<String, int>> getInitialBalances() async {
    final rows = await (_database.select(
      _database.walletsTable,
    )..where((tbl) => tbl.isDeleted.equals(false))).get();

    return {for (final row in rows) row.walletId: row.initialBalance};
  }

  @override
  Future<Map<String, String>> getCategoryParents() async {
    final rows = await (_database.select(_database.categoriesTable)
          ..where((c) => c.isDeleted.equals(false) & c.parentCategoryId.isNotNull()))
        .get();

    return {for (final row in rows) row.categoryId: row.parentCategoryId!};
  }

  @override
  Future<DateTime?> earliestTransactionDate() async {
    final txn = _database.transactionsTable;

    final query = _database.selectOnly(txn)
      ..addColumns([txn.transactionDate.min()])
      ..where(txn.isDeleted.equals(false));

    final row = await query.getSingleOrNull();
    return row?.read(txn.transactionDate.min());
  }

  @override
  Stream<void> watchChanges() => _database
      .tableUpdates(
        TableUpdateQuery.onAllTables([
          _database.transactionsTable,
          _database.walletsTable,
          _database.budgetsTable,
          // Dòng giao dịch hiện tên, icon, màu của danh mục.
          _database.categoriesTable,
        ]),
      )
      .map((_) {});
}

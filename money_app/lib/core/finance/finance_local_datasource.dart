import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../utils/map_in_chunks.dart';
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

  /// Kết quả đọc gần nhất, kèm số đếm thay đổi của SQLite lúc đó.
  ({int version, Future<List<TxnRow>> rows})? _latest;

  /// Một màn hình hỏi hàng chục con số, số nào cũng cần cả sổ. Đọc lại từ đầu cho từng số thì sổ
  /// vài nghìn giao dịch giật thấy rõ trên máy yếu, nên giữ lại tới khi sổ đổi.
  ///
  /// Hỏi thẳng SQLite chứ không nghe [watchChanges]: tín hiệu đó tới sau khi lệnh ghi đã trả về, nên
  /// vừa ghi xong mà đọc ngay là nhận số cũ.
  @override
  Future<List<TxnRow>> getRows() async {
    final counter = await _database.customSelect('SELECT total_changes() AS n').getSingle();
    final version = counter.read<int>('n');

    final latest = _latest;
    if (latest != null && latest.version == version) return latest.rows;

    final rows = _readRows();
    _latest = (version: version, rows: rows);
    try {
      return await rows;
    } catch (_) {
      // Không giữ lại lỗi.
      _latest = null;
      rethrow;
    }
  }

  Future<List<TxnRow>> _readRows() async {
    // SQL viết tay và chỉ lấy cột cần: cách đọc thường của drift tra từng cột cho từng dòng, chậm hơn
    // nhiều lần khi sổ có vài nghìn giao dịch.
    final rows = await _database.customSelect(
      'SELECT t.wallet_id, t.category_id, t.amount, t.transaction_type, t.transaction_date, '
      't.counterparty, t.due_date, t.exclude_from_report, t.event_id, t.created_by_name, '
      'w.currency, w.share_permission '
      'FROM transactions_table t INNER JOIN wallets_table w ON w.wallet_id = t.wallet_id '
      'WHERE t.is_deleted = 0 AND w.is_deleted = 0',
    ).get();

    return List.unmodifiable(
      await mapInChunks(
        rows,
        (row) => TxnRow(
          walletId: row.read('wallet_id'),
          categoryId: row.readNullable('category_id'),
          amount: row.read('amount'),
          type: row.read('transaction_type'),
          date: row.read('transaction_date'),
          counterparty: row.readNullable('counterparty'),
          dueDate: row.readNullable('due_date'),
          excludeFromReport: row.read('exclude_from_report'),
          eventId: row.readNullable('event_id'),
          createdByName: row.readNullable('created_by_name'),
          currency: row.read('currency'),
          isShared: row.data['share_permission'] != null,
        ),
      ),
    );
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
    final rows = await (_database.select(
      _database.categoriesTable,
    )..where((c) => c.isDeleted.equals(false) & c.parentCategoryId.isNotNull())).get();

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

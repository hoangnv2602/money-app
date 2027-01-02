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

  /// Như [getRows] nhưng chỉ những khoản trong kỳ, mỗi mốc bỏ trống là không chặn phía đó.
  ///
  /// Dựng cả sổ vài nghìn dòng mất hơn một giây trên máy yếu, mà màn đầu tiên chỉ cần một hai tháng.
  Future<List<TxnRow>> getRowsIn({DateTime? start, DateTime? end});

  /// Phát sinh tới hết [upTo], SQLite cộng sẵn thành một dòng cho mỗi ví và loại giao dịch. Chỉ dùng để
  /// tính số dư: ngày của dòng là ngày mới nhất trong nhóm.
  ///
  /// [byQuarterHour] thì mỗi 15 phút một dòng, đủ để tách ra từng ngày ở mọi múi giờ.
  Future<List<TxnRow>> getBalanceRows({DateTime? upTo, bool byQuarterHour = false});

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
    final version = await _version();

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

  Future<int> _version() async {
    final counter = await _database.customSelect('SELECT total_changes() AS n').getSingle();
    return counter.read<int>('n');
  }

  @override
  Future<List<TxnRow>> getRowsIn({DateTime? start, DateTime? end}) async {
    if (start == null && end == null) return getRows();

    final latest = _latest;
    if (latest != null && latest.version == await _version()) return latest.rows;

    return _readRows(start: start, end: end);
  }

  @override
  Future<List<TxnRow>> getBalanceRows({DateTime? upTo, bool byQuarterHour = false}) async {
    final rows = await _database.customSelect(
      'SELECT t.wallet_id, t.transaction_type, SUM(t.amount) AS amount, '
      'MAX(t.transaction_date) AS transaction_date, w.currency, w.share_permission '
      'FROM transactions_table t INNER JOIN wallets_table w ON w.wallet_id = t.wallet_id '
      'WHERE t.is_deleted = 0 AND w.is_deleted = 0 '
      '${upTo == null ? '' : 'AND t.transaction_date <= ? '}'
      'GROUP BY t.wallet_id, t.transaction_type'
      '${byQuarterHour ? ', t.transaction_date / 900' : ''}',
      variables: [if (upTo != null) Variable<DateTime>(upTo)],
    ).get();

    return mapInChunks(
      rows,
      (row) => TxnRow(
        walletId: row.read('wallet_id'),
        amount: row.read('amount'),
        type: row.read('transaction_type'),
        date: row.read('transaction_date'),
        currency: row.read('currency'),
        isShared: row.data['share_permission'] != null,
      ),
    );
  }

  Future<List<TxnRow>> _readRows({DateTime? start, DateTime? end}) async {
    // SQL viết tay và chỉ lấy cột cần: cách đọc thường của drift tra từng cột cho từng dòng, chậm hơn
    // nhiều lần khi sổ có vài nghìn giao dịch.
    final rows = await _database.customSelect(
      'SELECT t.wallet_id, t.category_id, t.amount, t.transaction_type, t.transaction_date, '
      't.counterparty, t.due_date, t.exclude_from_report, t.event_id, t.created_by_name, '
      'w.currency, w.share_permission '
      'FROM transactions_table t INNER JOIN wallets_table w ON w.wallet_id = t.wallet_id '
      'WHERE t.is_deleted = 0 AND w.is_deleted = 0 '
      '${start == null ? '' : 'AND t.transaction_date >= ? '}'
      '${end == null ? '' : 'AND t.transaction_date <= ?'}',
      variables: [
        if (start != null) Variable<DateTime>(start),
        if (end != null) Variable<DateTime>(end),
      ],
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

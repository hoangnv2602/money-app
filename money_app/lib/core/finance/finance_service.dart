import 'package:drift/drift.dart';

import '../utils/device_currency.dart';
import '../database/app_database.dart';
import '../utils/money.dart';
import 'debt_balance.dart';
import 'balance_history.dart';
import 'finance_calculator.dart';
import 'finance_local_datasource.dart';

typedef SpentReader =
    double Function({
      required DateTime startDate,
      required DateTime endDate,
      required String currency,
      String? walletId,
      Set<String> categoryIds,
      Set<String> exceptCategoryIds,
    });

/// Trả lời các câu hỏi về tiền bằng dữ liệu trong máy.
///
/// Đây là nơi duy nhất màn hình nên hỏi "tháng này tiêu bao nhiêu", "ví này còn bao
/// nhiêu" — không hỏi API nữa. Nhờ vậy mở app lúc không có mạng vẫn thấy đủ số.
class FinanceService {
  /// Chỉ dùng khi chưa có ví nào; có ví thì hỏi [resolveCurrency].
  static String get defaultCurrency => DeviceCurrency.code;

  final FinanceLocalDataSource _local;
  final AppDatabase _database;

  /// Nguồn thời gian. Tách ra được để test cố định mốc "bây giờ": số đã tiêu phụ thuộc
  /// mốc này (khoản ghi cho ngày mai chưa tính), nên test dùng giờ thật sẽ tự đỏ khi
  /// thời gian trôi qua.
  final DateTime Function() _clock;

  FinanceService(this._local, this._database, {DateTime Function()? clock})
    : _clock = clock ?? (() => DateTime.now().toUtc());

  Stream<void> watchChanges() => _local.watchChanges();

  /// Mốc tính số dư: hết ngày hôm nay theo giờ máy, cùng ranh giới với `TransactionPeriod`
  /// nên số dư khớp "Số dư cuối kỳ" của kỳ đang diễn ra.
  DateTime get endOfToday {
    final now = _clock().toLocal();
    return DateTime(now.year, now.month, now.day + 1).subtract(const Duration(seconds: 1));
  }

  /// Ngày của giao dịch cũ nhất; null khi chưa có giao dịch nào.
  Future<DateTime?> earliestTransactionDate() =>
      _local.earliestTransactionDate();

  /// Số dư hiện tại của một ví, tính bằng đơn vị hiển thị.
  Future<double> walletBalance(String walletId) async {
    final rows = await _local.getBalanceRows(upTo: endOfToday);
    final initial = (await _local.getInitialBalances())[walletId] ?? 0;

    return Money.fromStorage(
      FinanceCalculator.walletBalance(
        walletId: walletId,
        initialBalance: initial,
        rows: rows,
        upTo: endOfToday,
      ),
    );
  }

  /// Số dư của mọi ví cùng lúc — rẻ hơn gọi [walletBalance] cho từng ví, vì chỉ đọc
  /// bảng giao dịch một lần.
  Future<Map<String, double>> allWalletBalances() async {
    final rows = await _local.getBalanceRows(upTo: endOfToday);
    final initials = await _local.getInitialBalances();

    return {
      for (final entry in initials.entries)
        entry.key: Money.fromStorage(
          FinanceCalculator.walletBalance(
            walletId: entry.key,
            initialBalance: entry.value,
            rows: rows,
            upTo: endOfToday,
          ),
        ),
    };
  }

  /// Tổng thu/chi của một kỳ.
  ///
  /// [currency] bỏ trống thì suy ra giống hệt API: lọc theo ví thì lấy tiền của ví đó,
  /// xem gộp thì lấy theo ví mặc định. Không khớp cách suy này là app và server hiển
  /// thị hai loại tiền khác nhau cho cùng một màn hình.
  Future<Totals> totals({
    String? walletId,
    DateTime? start,
    DateTime? end,
    String? currency,
  }) async {
    final rows = await _local.getRowsIn(start: start, end: end);

    return FinanceCalculator.totals(
      rows: rows,
      currency: currency ?? await resolveCurrency(walletId),
      walletId: walletId,
      start: start,
      end: end,
    );
  }

  /// Số dư đầu kỳ và cuối kỳ, dùng cho phần tóm tắt của sổ giao dịch khi người dùng
  /// chọn chế độ hiển thị "Số dư đầu/cuối" thay vì "Tiền vào/Tiền ra" (xem
  /// `OverviewDisplayModeCubit`).
  ///
  /// [walletId] bỏ trống = gộp mọi ví cùng [currency] — hai vế chuyển ví giữa các ví đó
  /// tự triệt tiêu khi gộp, xem [FinanceCalculator.balanceUpTo].
  /// [start]/[end] lấy thẳng từ [TransactionLoaded], cùng quy ước: cả hai null là toàn
  /// bộ lịch sử, [end] null là kỳ "Tương lai" (không có điểm dừng).
  ///
  /// [countedOnly] bỏ ví đã lưu trữ và ví người dùng đã loại khỏi tổng, để khớp số dư ở Tổng quan.
  Future<(double opening, double closing)> periodBalance({
    required String currency,
    String? walletId,
    DateTime? start,
    DateTime? end,
    bool countedOnly = false,
  }) async {
    final wallets =
        await (_database.select(_database.walletsTable)..where(
              (tbl) =>
                  tbl.isDeleted.equals(false) & tbl.currency.equals(currency),
            ))
            .get();

    final walletIds = walletId != null
        ? {walletId}
        : wallets
              .where((w) => w.sharePermission == null &&
                    !(countedOnly && (w.excludeFromTotal || !w.isActive)))
              .map((w) => w.walletId)
              .toSet();

    final initialSum = wallets
        .where((w) => walletIds.contains(w.walletId))
        .fold<int>(0, (sum, w) => sum + w.initialBalance);

    // "Đầu kỳ" là số dư ngay TRƯỚC kỳ này. start = null nghĩa là xem toàn bộ lịch sử,
    // tức không có gì trước đó — đầu kỳ khi ấy đúng bằng số dư ban đầu của ví, không
    // tính giao dịch nào. Có start thì cắt ở một giây trước nó — Drift lưu DateTime độ
    // phân giải giây (xem transaction_period.dart), giống cách app tự tính ranh giới
    // giữa hai kỳ liền nhau ở đó.
    Future<int> balanceAt(DateTime? upTo) async =>
        initialSum +
        FinanceCalculator.balanceUpTo(
          rows: await _local.getBalanceRows(upTo: upTo),
          currency: currency,
          walletIds: walletIds,
          upTo: upTo,
        );

    final opening = start == null
        ? initialSum
        : await balanceAt(start.subtract(const Duration(seconds: 1)));
    final closing = await balanceAt(end);

    return (Money.fromStorage(opening), Money.fromStorage(closing));
  }

  /// Số dư cuối từng ngày, cùng phạm vi ví với [periodBalance].
  Future<BalanceHistory> balanceHistory({required String currency, String? walletId}) async {
    final wallets = await (_database.select(_database.walletsTable)
          ..where((w) => w.isDeleted.equals(false) & w.currency.equals(currency)))
        .get();
    final counted = wallets.where(
      (w) => walletId == null ? w.sharePermission == null : w.walletId == walletId,
    );
    final ids = {for (final wallet in counted) wallet.walletId};

    final netByDay = <DateTime, int>{};
    for (final row in await _local.getBalanceRows(byQuarterHour: true)) {
      if (row.isDeleted || !ids.contains(row.walletId)) continue;
      final date = row.date.toLocal();
      final day = DateTime(date.year, date.month, date.day);
      netByDay[day] = (netByDay[day] ?? 0) + TxnType.balanceSign(row.type) * row.amount;
    }

    return BalanceHistory.of(
      counted.fold(0, (sum, wallet) => sum + wallet.initialBalance),
      netByDay,
    );
  }

  /// Tổng thu (hoặc chi) gộp theo danh mục — xem [FinanceCalculator.categoryBreakdown].
  Future<List<CategoryAmount>> categoryBreakdown({
    required String currency,
    required bool isIncomeSide,
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) async {
    final rows = await _local.getRows();

    return FinanceCalculator.categoryBreakdown(
      rows: rows,
      currency: currency,
      isIncomeSide: isIncomeSide,
      walletId: walletId,
      start: start,
      end: end,
      categoryParents: await _local.getCategoryParents(),
    );
  }

  /// Thu/chi của từng người ghi — xem [FinanceCalculator.memberTotals].
  Future<Map<String?, Totals>> memberTotals({
    required String currency,
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) async => FinanceCalculator.memberTotals(
    rows: await _local.getRows(),
    currency: currency,
    walletId: walletId,
    start: start,
    end: end,
  );

  /// Tổng đúng một loại giao dịch — xem [FinanceCalculator.totalByType].
  Future<double> totalByType({
    required int type,
    required String currency,
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) async {
    final rows = await _local.getRows();

    return Money.fromStorage(
      FinanceCalculator.totalByType(
        rows: rows,
        type: type,
        currency: currency,
        walletId: walletId,
        start: start,
        end: end,
      ),
    );
  }

  /// Hàm tính số đã tiêu của từng ngân sách, đọc bảng giao dịch đúng một lần cho cả danh sách:
  /// ngân sách tuần lặp lại để lại hàng trăm kỳ cũ.
  ///
  /// [from]/[to] phải bao trùm kỳ của mọi ngân sách sẽ hỏi.
  Future<SpentReader> spentReader({required DateTime from, required DateTime to}) async {
    // Kỳ ngân sách là ngày lịch, giao dịch là thời điểm: nới hai ngày cho mọi múi giờ.
    const margin = Duration(days: 2);
    final rows = await _local.getRowsIn(start: from.subtract(margin), end: to.add(margin));
    final parents = await _local.getCategoryParents();
    final now = _clock();

    return ({
      required startDate,
      required endDate,
      required currency,
      walletId,
      categoryIds = const {},
      exceptCategoryIds = const {},
    }) => Money.fromStorage(
      FinanceCalculator.spent(
        rows: rows,
        startDate: startDate,
        endDate: endDate,
        currency: currency,
        now: now,
        walletId: walletId,
        categoryIds: categoryIds,
        exceptCategoryIds: exceptCategoryIds,
        categoryParents: parents,
      ),
    );
  }

  /// Id danh mục con → id danh mục cha.
  Future<Map<String, String>> categoryParents() => _local.getCategoryParents();

  /// Còn nợ nhau bao nhiêu với từng người — xem [FinanceCalculator.debts].
  Future<List<DebtBalance>> debts() async =>
      FinanceCalculator.debts(rows: await _local.getRows(), now: _clock());

  /// Đã thu/đã chi của từng sự kiện — xem [FinanceCalculator.eventTotals]. [sharedWallets]: id sự kiện của người
  /// khác → ví được chia sẻ.
  Future<Map<String, Map<String, ({double income, double expense})>>> eventTotals(
    Iterable<String> eventIds, {
    Map<String, String> sharedWallets = const {},
  }) async {
    final rows = await _local.getRows();

    return {
      for (final id in eventIds)
        id: FinanceCalculator.eventTotals(
          rows: rows,
          eventId: id,
          sharedWalletId: sharedWallets[id],
          now: _clock(),
        ).map(
          (currency, t) => MapEntry(currency, (
            income: Money.fromStorage(t.income),
            expense: Money.fromStorage(t.expense),
          )),
        ),
    };
  }

  Future<int> unnamedDebtCount() async =>
      FinanceCalculator.unnamedDebtCount(rows: await _local.getRows(), now: _clock());

  /// Loại tiền của những ví của chính mình, chưa xoá.
  Future<Map<String, String>> ownWalletCurrencies() async {
    final wallets = await (_database.select(_database.walletsTable)
          ..where((w) => w.isDeleted.equals(false) & w.sharePermission.isNull()))
        .get();
    return {for (final wallet in wallets) wallet.walletId: wallet.currency};
  }

  /// Loại tiền của từng ví — kể cả ví đã xoá, vì giao dịch của nó vẫn còn trong sổ.
  ///
  /// Bản ghi giao dịch không mang loại tiền. Màn nào cộng nhiều giao dịch của nhiều ví
  /// phải lọc theo đây trước, không thì 40 USD cộng thẳng vào tổng VND.
  Future<Map<String, String>> walletCurrencies() async {
    final wallets = await _database.select(_database.walletsTable).get();
    return {for (final wallet in wallets) wallet.walletId: wallet.currency};
  }

  /// Loại tiền của phạm vi đang xem — bản sao của `ResolveCurrencyAsync` bên API.
  Future<String> resolveCurrency(String? walletId) async {
    final wallets = await (_database.select(
      _database.walletsTable,
    )..where((tbl) => tbl.isDeleted.equals(false))).get();

    if (wallets.isEmpty) return defaultCurrency;

    if (walletId != null) {
      for (final wallet in wallets) {
        if (wallet.walletId == walletId) return wallet.currency;
      }
      return defaultCurrency;
    }

    // Ví được chia sẻ không quyết định loại tiền của mình.
    final own = wallets.where((w) => w.sharePermission == null).toList()
      ..sort((a, b) => a.isDefault != b.isDefault
          ? (a.isDefault ? -1 : 1)
          : a.createdAt.compareTo(b.createdAt));
    if (own.isNotEmpty) return own.first.currency;

    return defaultCurrency;
  }
}

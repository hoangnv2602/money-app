/// Các phép tính tiền, chạy tại máy.
///
/// Đây là bản sao có chủ đích của `TransactionRepository` bên API. Từ khi client tự
/// tính số, hai bên phải cho ra **đúng cùng một con số** — lệch nhau thì người dùng
/// thấy tháng 8 hiện một đằng trên app, một nẻo trên web-admin, và không ai biết bên
/// nào sai vì cả hai đều trông hợp lý.
///
/// Vì vậy mọi hàm ở đây:
/// - nhận và trả **số nguyên phần trăm đơn vị**, không dùng `double` ở giữa (xem [Money]);
/// - là hàm thuần, không đụng database, để kiểm chứng được bằng dữ liệu thật;
/// - có test đối chiếu từng con số với API trong `test/finance_parity_test.dart`.
///
/// Sửa bất cứ quy tắc nào ở đây thì phải sửa cả bên API và chạy lại bộ test đối chiếu.
library;

import 'debt_balance.dart';

/// Loại giao dịch, giữ đúng số của `DDD.Domain.Entities.TransactionType`.
class TxnType {
  const TxnType._();

  static const int income = 1;
  static const int expense = 2;
  static const int debt = 3;
  static const int transferOut = 4;
  static const int transferIn = 5;

  /// Vay/nợ chiều ngược lại với [debt]: trả nợ, cho vay — tiền ra khỏi ví.
  static const int debtOut = 6;

  /// Điều chỉnh số dư tăng lên cho khớp thực tế. Không phải thu nhập thật nên loại khỏi
  /// [FinanceCalculator.totals], giống hai vế chuyển tiền.
  static const int adjustmentIncrease = 7;

  /// Đối xứng với [adjustmentIncrease]: điều chỉnh số dư giảm xuống.
  static const int adjustmentDecrease = 8;

  /// Dấu khi cộng vào số dư ví — khớp với `TransactionTypeExtensions.BalanceSign`.
  static int balanceSign(int type) => switch (type) {
    income || debt || transferIn || adjustmentIncrease => 1,
    expense || transferOut || debtOut || adjustmentDecrease => -1,
    _ => 0,
  };

  /// Dòng tiền thật ra/vào ví. Hai vế chuyển tiền và hai chiều điều chỉnh số dư chỉ
  /// dời/vá tiền, không phải khoản thu chi có thật, nên cộng vào tổng là bịa ra số.
  ///
  /// Khoản vay/trả nợ có tính: nó làm số dư đổi thật (xem [balanceSign]).
  static bool isRealCashFlow(int type) =>
      type == income || type == expense || type == debt || type == debtOut;

  static bool isAdjustment(int type) =>
      type == adjustmentIncrease || type == adjustmentDecrease;
}

/// Một dòng giao dịch đã ghép sẵn loại tiền của ví.
///
/// Loại tiền nằm ở ví chứ không ở giao dịch, nhưng mọi phép cộng đều phải lọc theo nó,
/// nên chỗ gọi phải ghép trước — bắt buộc phải có, không cho quên.
class TxnRow {
  final String walletId;
  final String? categoryId;

  /// Số nguyên phần trăm đơn vị.
  final int amount;

  final int type;
  final DateTime date;

  /// Người vay hoặc cho vay, và ngày hẹn trả. Chỉ có ở khoản vay/nợ.
  final String? counterparty;
  final DateTime? dueDate;

  /// Đứng ngoài báo cáo, ngân sách và tổng thu/chi. Số dư ví và sổ nợ vẫn tính.
  final bool excludeFromReport;

  final String? eventId;

  /// Người khác ghi vào ví dùng chung; null = chính người đang dùng app.
  final String? createdByName;

  /// Loại tiền của ví chứa giao dịch này.
  final String currency;

  final bool isDeleted;

  /// Nằm trong ví người khác chia sẻ. Chỉ tính khi xem riêng đúng ví đó: gộp vào tổng của
  /// mình là cộng tiền của người khác thành tiền mình.
  final bool isShared;

  const TxnRow({
    required this.walletId,
    this.categoryId,
    required this.amount,
    required this.type,
    required this.date,
    this.counterparty,
    this.dueDate,
    this.excludeFromReport = false,
    this.eventId,
    this.createdByName,
    required this.currency,
    this.isDeleted = false,
    this.isShared = false,
  });
}

/// Tổng thu/chi của một phạm vi.
class Totals {
  /// Số nguyên phần trăm đơn vị.
  final int income;
  final int expense;

  /// Hai vế chuyển ví, **không** nằm trong [income]/[expense].
  ///
  /// Vẫn tính ra vì sổ giao dịch có hiện những dòng đó: không có hai số này thì phần
  /// tóm tắt hiện "tiền vào 0" ngay bên trên một dòng cộng tiền 5 triệu, và không có
  /// cách nào giải thích cho người dùng.
  final int transferIn;
  final int transferOut;

  /// Điều chỉnh số dư tăng/giảm, **không** nằm trong [income]/[expense] — cùng lý do
  /// với [transferIn]/[transferOut]: không phải thu nhập hay chi tiêu thật.
  final int adjustmentIncrease;
  final int adjustmentDecrease;

  /// Khoản không tính vào báo cáo, cùng lý do với hai cặp trên.
  final int excludedIncome;
  final int excludedExpense;

  /// Đếm **mọi** giao dịch trong phạm vi, kể cả hai vế chuyển tiền — khớp với API,
  /// nơi count dùng để biết còn dữ liệu để tải thêm hay không.
  final int count;

  const Totals({
    this.income = 0,
    this.expense = 0,
    this.transferIn = 0,
    this.transferOut = 0,
    this.adjustmentIncrease = 0,
    this.adjustmentDecrease = 0,
    this.excludedIncome = 0,
    this.excludedExpense = 0,
    this.count = 0,
  });

  int get net => income - expense;

  /// Phạm vi này có dịch chuyển tiền giữa các ví hay không.
  bool get hasTransfers => transferIn != 0 || transferOut != 0;

  /// Phạm vi này có điều chỉnh số dư hay không.
  bool get hasAdjustments => adjustmentIncrease != 0 || adjustmentDecrease != 0;

  bool get hasExcluded => excludedIncome != 0 || excludedExpense != 0;
}

/// Tổng đã gộp theo một danh mục, dùng cho biểu đồ "Báo cáo theo nhóm".
class CategoryAmount {
  /// Null nghĩa là giao dịch không gắn danh mục (hiếm, nhưng xảy ra với dữ liệu cũ).
  final String? categoryId;

  /// Số nguyên phần trăm đơn vị.
  final int amount;

  const CategoryAmount({required this.categoryId, required this.amount});
}

class FinanceCalculator {
  const FinanceCalculator._();

  static bool _isOutside(TxnRow row, String? walletId) =>
      walletId == null ? row.isShared : row.walletId != walletId;

  /// Số dư ví = số dư ban đầu + tổng phát sinh.
  ///
  /// [upTo] chặn khoản ghi trước: tiền nhà tháng sau chưa làm tiền rời khỏi ví hôm nay.
  ///
  /// Không có cột số dư lưu sẵn: cột như vậy lệch ngay lần đầu người dùng sửa hoặc xoá
  /// một giao dịch. Chuyển tiền **có** tính ở đây (khác với thu/chi) vì nó thật sự làm
  /// tiền rời khỏi ví này sang ví kia.
  static int walletBalance({
    required String walletId,
    required int initialBalance,
    required Iterable<TxnRow> rows,
    required DateTime upTo,
  }) {
    var balance = initialBalance;

    for (final row in rows) {
      if (row.isDeleted || row.walletId != walletId || row.date.isAfter(upTo)) continue;
      balance += TxnType.balanceSign(row.type) * row.amount;
    }

    return balance;
  }

  /// Tổng thu/chi của một phạm vi, dùng cho sổ giao dịch.
  ///
  /// [end] null nghĩa là "từ [start] trở về sau" (kỳ tương lai). Khác với [spent], hàm
  /// này **không** tự cắt ở thời điểm hiện tại: người dùng mở tab tương lai chính là để
  /// xem những khoản đã ghi trước.
  static Totals totals({
    required Iterable<TxnRow> rows,
    required String currency,
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) {
    var income = 0;
    var expense = 0;
    var transferIn = 0;
    var transferOut = 0;
    var adjustmentIncrease = 0;
    var adjustmentDecrease = 0;
    var excludedIncome = 0;
    var excludedExpense = 0;
    var count = 0;

    for (final row in rows) {
      if (row.isDeleted) continue;
      if (row.currency != currency) continue;
      if (_isOutside(row, walletId)) continue;
      if (start != null && row.date.isBefore(start)) continue;
      if (end != null && row.date.isAfter(end)) continue;

      count++;

      // Khoản vay tính là tiền vào: nó làm số dư ví tăng thật, bỏ ra ngoài thì phần
      // tóm tắt mâu thuẫn với chính số dư hiện ngay bên trên. Trả nợ/cho vay (debtOut)
      // đối xứng ở chiều ngược lại nên gộp vào chi, cùng lý do.
      if (row.type == TxnType.income || row.type == TxnType.debt) {
        row.excludeFromReport ? excludedIncome += row.amount : income += row.amount;
      }
      if (row.type == TxnType.expense || row.type == TxnType.debtOut) {
        row.excludeFromReport ? excludedExpense += row.amount : expense += row.amount;
      }
      if (row.type == TxnType.transferIn) transferIn += row.amount;
      if (row.type == TxnType.transferOut) transferOut += row.amount;
      if (row.type == TxnType.adjustmentIncrease) adjustmentIncrease += row.amount;
      if (row.type == TxnType.adjustmentDecrease) adjustmentDecrease += row.amount;
    }

    return Totals(
      income: income,
      expense: expense,
      transferIn: transferIn,
      transferOut: transferOut,
      adjustmentIncrease: adjustmentIncrease,
      adjustmentDecrease: adjustmentDecrease,
      excludedIncome: excludedIncome,
      excludedExpense: excludedExpense,
      count: count,
    );
  }

  /// Thu/chi của từng người ghi trong ví dùng chung, khoá null là chính mình. Cộng mọi người
  /// lại thì bằng đúng [totals] của cùng phạm vi.
  static Map<String?, Totals> memberTotals({
    required Iterable<TxnRow> rows,
    required String currency,
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) {
    final byMember = <String?, List<TxnRow>>{};
    for (final row in rows) {
      byMember.putIfAbsent(row.createdByName, () => []).add(row);
    }

    return {
      for (final MapEntry(:key, :value) in byMember.entries)
        key: totals(rows: value, currency: currency, walletId: walletId, start: start, end: end),
    }..removeWhere((_, t) => t.income == 0 && t.expense == 0);
  }

  /// Tổng thu (hoặc chi) gộp theo danh mục, dùng cho biểu đồ tròn của màn báo cáo.
  ///
  /// Cùng cách phân loại với [totals]: [isIncomeSide] gộp cả [TxnType.debt] vào bên thu,
  /// và [TxnType.debtOut] vào bên chi — vì cùng dấu số dư ([TxnType.balanceSign]). Không
  /// tách riêng thì tổng các lát bánh sẽ không khớp con số "Khoản thu"/"Khoản chi" ở
  /// phần tổng phía trên, và người dùng thấy hai chỗ trên cùng một màn hình lệch nhau.
  ///
  /// Khoản ở danh mục con gộp vào danh mục cha theo [categoryParents] (id con → id cha),
  /// để khớp với "đã chi" của ngân sách danh mục cha.
  ///
  /// Sắp xếp giảm dần theo số tiền — chỗ gọi vẽ biểu đồ không phải tự sắp lại.
  static List<CategoryAmount> categoryBreakdown({
    required Iterable<TxnRow> rows,
    required String currency,
    required bool isIncomeSide,
    String? walletId,
    DateTime? start,
    DateTime? end,
    Map<String, String> categoryParents = const {},
  }) {
    final totals = <String?, int>{};

    for (final row in rows) {
      if (row.isDeleted || row.excludeFromReport) continue;
      if (row.currency != currency) continue;
      if (_isOutside(row, walletId)) continue;
      if (start != null && row.date.isBefore(start)) continue;
      if (end != null && row.date.isAfter(end)) continue;

      final matchesSide = isIncomeSide
          ? (row.type == TxnType.income || row.type == TxnType.debt)
          : (row.type == TxnType.expense || row.type == TxnType.debtOut);
      if (!matchesSide) continue;

      final categoryId = categoryParents[row.categoryId] ?? row.categoryId;
      totals[categoryId] = (totals[categoryId] ?? 0) + row.amount;
    }

    final result = [
      for (final entry in totals.entries)
        CategoryAmount(categoryId: entry.key, amount: entry.value),
    ]..sort((a, b) => b.amount.compareTo(a.amount));

    return result;
  }

  /// Tổng đúng một loại giao dịch, không gộp ý nghĩa như [totals] — dùng cho các dòng
  /// "Nợ"/"Cho vay" ở màn báo cáo, tách riêng khỏi khoản thu/chi đã gộp ở trên.
  static int totalByType({
    required Iterable<TxnRow> rows,
    required int type,
    required String currency,
    String? walletId,
    DateTime? start,
    DateTime? end,
  }) {
    var total = 0;

    for (final row in rows) {
      if (row.isDeleted || row.excludeFromReport) continue;
      if (row.type != type) continue;
      if (row.currency != currency) continue;
      if (_isOutside(row, walletId)) continue;
      if (start != null && row.date.isBefore(start)) continue;
      if (end != null && row.date.isAfter(end)) continue;

      total += row.amount;
    }

    return total;
  }

  /// Số dư của các ví trong [walletIds] (cùng [currency]) tính tới [upTo] — bao gồm mọi
  /// giao dịch có ngày `<= upTo`. [upTo] bỏ trống = không giới hạn (tính hết, dùng cho
  /// kỳ "Tương lai" — [end] null nghĩa là "từ đầu kỳ trở về sau", không có điểm dừng).
  ///
  /// Khác [totals]: chuyển ví **có** tính ở đây (giống [walletBalance]) vì nó thật sự
  /// làm đổi số dư, dù không phải thu/chi. Gộp nhiều ví cùng loại tiền thì hai vế
  /// chuyển ví giữa các ví đó tự triệt tiêu lẫn nhau — cùng đúng như cộng riêng từng ví.
  static int balanceUpTo({
    required Iterable<TxnRow> rows,
    required String currency,
    required Set<String> walletIds,
    DateTime? upTo,
  }) {
    var delta = 0;

    for (final row in rows) {
      if (row.isDeleted) continue;
      if (row.currency != currency) continue;
      if (!walletIds.contains(row.walletId)) continue;
      if (upTo != null && row.date.isAfter(upTo)) continue;

      delta += TxnType.balanceSign(row.type) * row.amount;
    }

    return delta;
  }

  /// Tổng thu/chi của một sự kiện, tách theo loại tiền: chuyến đi nước ngoài thường có cả
  /// khoản VND lẫn USD.
  ///
  /// Khoản [TxnRow.excludeFromReport] vẫn tính: người dùng mở sự kiện để biết chuyến đi tốn
  /// bao nhiêu, kể cả phần họ không muốn thấy trong báo cáo tháng.
  ///
  /// [sharedWalletId] là ví của sự kiện do người khác chia sẻ: chỉ tính khoản trong ví đó.
  static Map<String, ({int income, int expense})> eventTotals({
    required Iterable<TxnRow> rows,
    required String eventId,
    String? sharedWalletId,
    required DateTime now,
  }) {
    final result = <String, ({int income, int expense})>{};

    for (final row in rows) {
      if (row.isDeleted || row.eventId != eventId) continue;
      if (sharedWalletId == null ? row.isShared : row.walletId != sharedWalletId) continue;
      if (!TxnType.isRealCashFlow(row.type) || row.date.isAfter(now)) continue;

      final isIncome = TxnType.balanceSign(row.type) > 0;
      final old = result[row.currency] ?? (income: 0, expense: 0);
      result[row.currency] = (
        income: old.income + (isIncome ? row.amount : 0),
        expense: old.expense + (isIncome ? 0 : row.amount),
      );
    }

    return result;
  }

  static bool _isOwnDebt(TxnRow row, DateTime now) =>
      !row.isDeleted &&
      !row.isShared &&
      (row.type == TxnType.debt || row.type == TxnType.debtOut) &&
      !row.date.isAfter(now);

  /// Còn nợ nhau bao nhiêu với từng người, tách riêng từng loại tiền.
  ///
  /// Chỉ cần chiều tiền chứ không cần biết "cho vay" hay "trả nợ": đưa cho họ nhiều hơn
  /// nhận về thì họ nợ mình, và ngược lại. Khoản ghi trước cho ngày sau chưa xảy ra nên
  /// chưa tính.
  static List<DebtBalance> debts({required Iterable<TxnRow> rows, required DateTime now}) {
    final groups = <(String, String), List<TxnRow>>{};
    for (final row in rows) {
      final name = DebtBalance.keyOf(row.counterparty ?? '');
      if (name.isEmpty || !_isOwnDebt(row, now)) continue;
      groups.putIfAbsent((name, row.currency), () => []).add(row);
    }

    final result = <DebtBalance>[];
    for (final group in groups.values) {
      group.sort((a, b) => a.date.compareTo(b.date));
      final net = group.fold(0, (sum, r) => sum - TxnType.balanceSign(r.type) * r.amount);

      result.add(DebtBalance(
        // Cách viết của lần ghi gần nhất.
        name: group.last.counterparty!.trim(),
        currency: group.last.currency,
        net: net,
        walletId: group.last.walletId,
        dueDate: _nearestDue(group, net),
      ));
    }

    // Khoản có hạn gần nhất lên đầu, rồi tới số tiền lớn.
    return result
      ..sort((a, b) => switch ((a.dueDate, b.dueDate)) {
            (final x?, final y?) => x.compareTo(y),
            (_?, null) => -1,
            (null, _?) => 1,
            _ => b.net.abs().compareTo(a.net.abs()),
          });
  }

  /// Khoản cũ được trả trước: đã trả đủ khoản tháng 1 thì hạn của nó không còn nghĩa nữa.
  static DateTime? _nearestDue(List<TxnRow> group, int net) {
    if (net == 0) return null;

    final direction = net > 0 ? TxnType.debtOut : TxnType.debt;
    var paid = group
        .where((r) => r.type != direction)
        .fold(0, (sum, r) => sum + r.amount);

    DateTime? nearest;
    for (final row in group.where((r) => r.type == direction)) {
      if (paid >= row.amount) {
        paid -= row.amount;
        continue;
      }
      paid = 0;
      final due = row.dueDate;
      if (due != null && (nearest == null || due.isBefore(nearest))) nearest = due;
    }
    return nearest;
  }

  /// Khoản vay/nợ chưa ghi tên người, nên không nằm trong [debts].
  static int unnamedDebtCount({required Iterable<TxnRow> rows, required DateTime now}) => rows
      .where((r) => _isOwnDebt(r, now) && (r.counterparty ?? '').trim().isEmpty)
      .length;

  /// Số đã tiêu của một ngân sách trong kỳ [startDate]..[endDate] (bao gồm cả hai đầu).
  ///
  /// Khác [totals] ở ba chỗ, và cả ba đều từng là lỗi thật:
  /// - chỉ tính [TxnType.expense], chuyển tiền không phải chi tiêu;
  /// - cắt ở [now] — khoản ghi cho ngày mai chưa tiêu nên chưa trừ vào hạn mức;
  /// - lọc theo loại tiền của ngân sách — hạn mức VND không được cộng khoản chi USD.
  ///
  /// Ngân sách của danh mục cha gồm cả khoản chi ở các danh mục con; [categoryParents] là
  /// id danh mục con → id cha. [categoryIds] rỗng = mọi danh mục; [exceptCategoryIds] là những
  /// danh mục đã có ngân sách riêng, dùng cho ngân sách "các danh mục còn lại".
  static int spent({
    required Iterable<TxnRow> rows,
    required DateTime startDate,
    required DateTime endDate,
    required String currency,
    required DateTime now,
    String? walletId,
    Set<String> categoryIds = const {},
    Set<String> exceptCategoryIds = const {},
    Map<String, String> categoryParents = const {},
  }) {
    bool isIn(Set<String> ids, TxnRow row) =>
        ids.contains(row.categoryId) || ids.contains(categoryParents[row.categoryId]);

    var total = 0;
    // So sánh theo NGÀY lịch tại múi giờ của máy (giống cách [row.date]/[startDate]/
    // [endDate] đã tự nhiên là DateTime cục bộ khi đọc ra từ Drift) — không dựng
    // DateTime.utc ở đây, tránh lệch múi giờ khi so với các mốc cục bộ khác.
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);

    for (final row in rows) {
      if (row.isDeleted || row.excludeFromReport) continue;
      if (row.type != TxnType.expense) continue;
      if (row.currency != currency) continue;

      final day = DateTime(row.date.year, row.date.month, row.date.day);
      if (day.isBefore(start) || day.isAfter(end)) continue;
      if (row.date.isAfter(now)) continue;
      if (_isOutside(row, walletId)) continue;
      if (categoryIds.isNotEmpty && !isIn(categoryIds, row)) continue;
      if (isIn(exceptCategoryIds, row)) continue;

      total += row.amount;
    }

    return total;
  }

  /// Tiến độ mục tiêu tiết kiệm, tính từ số dư ví gắn kèm.
  ///
  /// Chặn trên ở 100: đã vượt mục tiêu thì thanh tiến độ không tràn ra ngoài.
  static double goalProgressPercent({
    required int currentAmount,
    required int targetAmount,
  }) {
    if (targetAmount <= 0) return 0;

    final percent = currentAmount / targetAmount * 100;
    return percent > 100 ? 100 : percent;
  }

  /// Còn thiếu bao nhiêu để đạt mục tiêu; 0 khi đã đạt hoặc vượt.
  static int goalRemainingAmount({
    required int currentAmount,
    required int targetAmount,
  }) {
    final remaining = targetAmount - currentAmount;
    return remaining > 0 ? remaining : 0;
  }

  /// Số ngày còn lại tới hạn; âm nghĩa là đã quá hạn. Null khi không đặt hạn.
  ///
  /// So theo ngày, bỏ giờ phút: một mục tiêu hết hạn lúc nửa đêm không nên hiện "còn 0
  /// ngày" suốt cả hôm đó rồi đột ngột nhảy sang "quá hạn" giữa đêm.
  static int? goalDaysLeft({
    required DateTime? targetDate,
    required DateTime now,
  }) {
    if (targetDate == null) return null;

    final target = DateTime.utc(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );
    final today = DateTime.utc(now.year, now.month, now.day);
    return target.difference(today).inDays;
  }

  /// Cần để dành mỗi tháng để kịp hạn. Null khi không đặt hạn, đã đạt, hoặc hạn đã qua.
  ///
  /// Chia đều phần còn thiếu cho số tháng còn lại, tối thiểu một tháng.
  static int? goalMonthlyContributionNeeded({
    required int remainingAmount,
    required int? daysLeft,
  }) {
    if (remainingAmount <= 0 || daysLeft == null || daysLeft <= 0) return null;

    final months = (daysLeft / 30.0).ceil();
    final perMonth = remainingAmount / (months < 1 ? 1 : months);

    // Server làm tròn ở mức đơn vị tiền tệ nguyên (decimal, trước khi nhân 100 để
    // lưu trữ), không phải ở mức lưu trữ — làm tròn thẳng ở mức lưu trữ ra kết quả lẻ
    // hơn (vd. .57 thay vì tròn lên nguyên đồng) và lệch với API.
    return (perMonth / 100).round() * 100;
  }

  /// 1=Đang thực hiện, 2=Hoàn thành, 3=Quá hạn.
  ///
  /// Đủ tiền là hoàn thành dù đã quá hạn; quá hạn mà chưa đủ mới tính là trễ.
  static int goalStatus({
    required int remainingAmount,
    required int? daysLeft,
  }) {
    if (remainingAmount <= 0) return 2;
    if (daysLeft != null && daysLeft < 0) return 3;
    return 1;
  }
}

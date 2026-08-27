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

  /// Dấu khi cộng vào số dư ví — khớp với `TransactionTypeExtensions.BalanceSign`.
  static int balanceSign(int type) => switch (type) {
    income || debt || transferIn => 1,
    expense || transferOut || debtOut => -1,
    _ => 0,
  };

  /// Dòng tiền thật ra/vào ví. Hai vế chuyển tiền chỉ dời tiền giữa hai ví của cùng một
  /// người, cộng vào tổng là bịa ra khoản thu chi không có thật.
  ///
  /// Khoản vay/trả nợ có tính: nó làm số dư đổi thật (xem [balanceSign]).
  static bool isRealCashFlow(int type) =>
      type == income || type == expense || type == debt || type == debtOut;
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

  /// Loại tiền của ví chứa giao dịch này.
  final String currency;

  final bool isDeleted;

  const TxnRow({
    required this.walletId,
    this.categoryId,
    required this.amount,
    required this.type,
    required this.date,
    required this.currency,
    this.isDeleted = false,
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

  /// Đếm **mọi** giao dịch trong phạm vi, kể cả hai vế chuyển tiền — khớp với API,
  /// nơi count dùng để biết còn dữ liệu để tải thêm hay không.
  final int count;

  const Totals({
    this.income = 0,
    this.expense = 0,
    this.transferIn = 0,
    this.transferOut = 0,
    this.count = 0,
  });

  int get net => income - expense;

  /// Phạm vi này có dịch chuyển tiền giữa các ví hay không.
  bool get hasTransfers => transferIn != 0 || transferOut != 0;
}

class FinanceCalculator {
  const FinanceCalculator._();

  /// Số dư ví = số dư ban đầu + tổng phát sinh.
  ///
  /// Không có cột số dư lưu sẵn: cột như vậy lệch ngay lần đầu người dùng sửa hoặc xoá
  /// một giao dịch. Chuyển tiền **có** tính ở đây (khác với thu/chi) vì nó thật sự làm
  /// tiền rời khỏi ví này sang ví kia.
  static int walletBalance({
    required String walletId,
    required int initialBalance,
    required Iterable<TxnRow> rows,
  }) {
    var balance = initialBalance;

    for (final row in rows) {
      if (row.isDeleted || row.walletId != walletId) continue;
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
    var count = 0;

    for (final row in rows) {
      if (row.isDeleted) continue;
      if (row.currency != currency) continue;
      if (walletId != null && row.walletId != walletId) continue;
      if (start != null && row.date.isBefore(start)) continue;
      if (end != null && row.date.isAfter(end)) continue;

      count++;

      // Khoản vay tính là tiền vào: nó làm số dư ví tăng thật, bỏ ra ngoài thì phần
      // tóm tắt mâu thuẫn với chính số dư hiện ngay bên trên. Trả nợ/cho vay (debtOut)
      // đối xứng ở chiều ngược lại nên gộp vào chi, cùng lý do.
      if (row.type == TxnType.income || row.type == TxnType.debt) {
        income += row.amount;
      }
      if (row.type == TxnType.expense || row.type == TxnType.debtOut) {
        expense += row.amount;
      }
      if (row.type == TxnType.transferIn) transferIn += row.amount;
      if (row.type == TxnType.transferOut) transferOut += row.amount;
    }

    return Totals(
      income: income,
      expense: expense,
      transferIn: transferIn,
      transferOut: transferOut,
      count: count,
    );
  }

  /// Số đã tiêu của một ngân sách trong tháng.
  ///
  /// Khác [totals] ở ba chỗ, và cả ba đều từng là lỗi thật:
  /// - chỉ tính [TxnType.expense], chuyển tiền không phải chi tiêu;
  /// - cắt ở [now] — khoản ghi cho ngày mai chưa tiêu nên chưa trừ vào hạn mức;
  /// - lọc theo loại tiền của ngân sách — hạn mức VND không được cộng khoản chi USD.
  static int spent({
    required Iterable<TxnRow> rows,
    required int month,
    required int year,
    required String currency,
    required DateTime now,
    String? walletId,
    String? categoryId,
  }) {
    var total = 0;

    for (final row in rows) {
      if (row.isDeleted) continue;
      if (row.type != TxnType.expense) continue;
      if (row.currency != currency) continue;
      if (row.date.month != month || row.date.year != year) continue;
      if (row.date.isAfter(now)) continue;
      if (walletId != null && row.walletId != walletId) continue;
      if (categoryId != null && row.categoryId != categoryId) continue;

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
  static int? goalDaysLeft({required DateTime? targetDate, required DateTime now}) {
    if (targetDate == null) return null;

    final target = DateTime.utc(targetDate.year, targetDate.month, targetDate.day);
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
  static int goalStatus({required int remainingAmount, required int? daysLeft}) {
    if (remainingAmount <= 0) return 2;
    if (daysLeft != null && daysLeft < 0) return 3;
    return 1;
  }
}

import '../database/app_database.dart';
import '../utils/money.dart';
import 'finance_calculator.dart';
import 'finance_local_datasource.dart';

/// Trả lời các câu hỏi về tiền bằng dữ liệu trong máy.
///
/// Đây là nơi duy nhất màn hình nên hỏi "tháng này tiêu bao nhiêu", "ví này còn bao
/// nhiêu" — không hỏi API nữa. Nhờ vậy mở app lúc không có mạng vẫn thấy đủ số.
class FinanceService {
  static const String defaultCurrency = 'VND';

  final FinanceLocalDataSource _local;
  final AppDatabase _database;

  /// Nguồn thời gian. Tách ra được để test cố định mốc "bây giờ": số đã tiêu phụ thuộc
  /// mốc này (khoản ghi cho ngày mai chưa tính), nên test dùng giờ thật sẽ tự đỏ khi
  /// thời gian trôi qua.
  final DateTime Function() _clock;

  FinanceService(this._local, this._database, {DateTime Function()? clock})
    : _clock = clock ?? (() => DateTime.now().toUtc());

  Stream<void> watchChanges() => _local.watchChanges();

  /// Ngày của giao dịch cũ nhất; null khi chưa có giao dịch nào.
  Future<DateTime?> earliestTransactionDate() => _local.earliestTransactionDate();

  /// Số dư hiện tại của một ví, tính bằng đơn vị hiển thị.
  Future<double> walletBalance(String walletId) async {
    final rows = await _local.getRows();
    final initial = (await _local.getInitialBalances())[walletId] ?? 0;

    return Money.fromStorage(
      FinanceCalculator.walletBalance(
        walletId: walletId,
        initialBalance: initial,
        rows: rows,
      ),
    );
  }

  /// Số dư của mọi ví cùng lúc — rẻ hơn gọi [walletBalance] cho từng ví, vì chỉ đọc
  /// bảng giao dịch một lần.
  Future<Map<String, double>> allWalletBalances() async {
    final rows = await _local.getRows();
    final initials = await _local.getInitialBalances();

    return {
      for (final entry in initials.entries)
        entry.key: Money.fromStorage(
          FinanceCalculator.walletBalance(
            walletId: entry.key,
            initialBalance: entry.value,
            rows: rows,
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
    final rows = await _local.getRows();

    return FinanceCalculator.totals(
      rows: rows,
      currency: currency ?? await resolveCurrency(walletId),
      walletId: walletId,
      start: start,
      end: end,
    );
  }

  /// Số đã tiêu của một ngân sách trong tháng.
  Future<double> spent({
    required int month,
    required int year,
    required String currency,
    String? walletId,
    String? categoryId,
    DateTime? now,
  }) async {
    final rows = await _local.getRows();

    return Money.fromStorage(
      FinanceCalculator.spent(
        rows: rows,
        month: month,
        year: year,
        currency: currency,
        now: now ?? _clock(),
        walletId: walletId,
        categoryId: categoryId,
      ),
    );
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

    for (final wallet in wallets) {
      if (wallet.isDefault) return wallet.currency;
    }

    return defaultCurrency;
  }
}

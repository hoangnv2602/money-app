import '../entities/transaction.dart';
import '../../../../core/locale/app_text.dart';

/// Sinh bảng và nội dung CSV từ danh sách giao dịch. Hàm thuần, không đụng file hệ thống — dễ
/// test và tách khỏi việc lưu/chia sẻ file (xem `core/utils/file_export.dart`).
class TransactionCsvExporter {
  const TransactionCsvExporter._();

  static List<String> get header => [
    appText.quickEntryDate,
    appText.walletLabel,
    appText.csvType,
    appText.category,
    appText.amount,
    appText.csvCurrency,
    appText.note,
    appText.debtPerson,
    appText.debtDueDate,
  ];

  /// [currencyByWalletId] để ghi rõ đơn vị tiền từng dòng — bảng tính không tự biết ví
  /// nào là VND, ví nào là USD, và app không có tỷ giá để quy đổi hộ.
  ///
  /// [walletNameById]/[categoryNameById] tra theo id thay vì đọc thẳng
  /// `t.walletName`/`t.categoryName`: cache SQLite ở máy không lưu hai tên này (bảng
  /// giao dịch chỉ giữ id), nên đọc lại từ cache luôn cho ra `null` — hai map này lấy
  /// từ danh sách ví/danh mục đã tải đầy đủ, đáng tin hơn field trên chính giao dịch.
  static String build(
    List<Transaction> transactions,
    Map<String, String> currencyByWalletId, {
    Map<String, String> walletNameById = const {},
    Map<String, String> categoryNameById = const {},
  }) =>
      encode(rows(
        transactions,
        currencyByWalletId,
        walletNameById: walletNameById,
        categoryNameById: categoryNameById,
      ));

  /// Bảng gồm cả dòng tiêu đề, mới nhất đứng trước. Ô ngày là `DateTime`, ô tiền là `double`,
  /// để file Excel có ngày và số thật.
  static List<List<Object?>> rows(
    List<Transaction> transactions,
    Map<String, String> currencyByWalletId, {
    Map<String, String> walletNameById = const {},
    Map<String, String> categoryNameById = const {},
  }) {
    final sorted = [...transactions]
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

    return [
      header,
      for (final t in sorted)
        [
          t.transactionDate.toLocal(),
          walletNameById[t.walletId] ?? t.walletName ?? '',
          t.type.displayName,
          t.isTransfer ? '' : (categoryNameById[t.categoryId] ?? t.categoryName ?? ''),
          // Âm cho khoản làm giảm số dư ví, khớp với `FinanceCalculator.balanceSign`, để cộng
          // thẳng cột này trong bảng tính ra đúng chiều.
          t.type.isOutgoing ? -t.amount : t.amount,
          currencyByWalletId[t.walletId] ?? '',
          t.note ?? '',
          t.counterparty ?? '',
          t.dueDate?.toLocal(),
        ],
    ];
  }

  static String encode(List<List<Object?>> rows) {
    final buffer = StringBuffer()
      // BOM để Excel nhận đúng file là UTF-8, không thì chữ có dấu hiện thành ký tự lạ.
      ..write('\uFEFF');
    for (final row in rows) {
      buffer.writeln(_row([
        for (final cell in row)
          switch (cell) {
            null => '',
            final DateTime date => _formatDate(date),
            final double amount => _formatAmount(amount),
            _ => '$cell',
          },
      ]));
    }
    return buffer.toString();
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    // Bản tiếng nước ngoài ghi năm trước: 03/04 mỗi nước đọc một kiểu.
    return appText.localeName == 'vi'
        ? '${two(local.day)}/${two(local.month)}/${local.year}'
        : '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  /// Không dùng dấu phân cách nghìn: "150.000" có dấu chấm dễ bị đọc nhầm thành số thập phân
  /// khi mở CSV. Số nguyên thì bỏ hẳn phần thập phân cho gọn.
  static String _formatAmount(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);

  static String _row(List<String> fields) => fields.map(_escape).join(',');

  static String _escape(String field) {
    final needsQuoting = field.contains(',') || field.contains('"') || field.contains('\n');
    if (!needsQuoting) return field;
    return '"${field.replaceAll('"', '""')}"';
  }
}

import '../entities/transaction.dart';

/// Sinh nội dung CSV từ danh sách giao dịch. Hàm thuần, không đụng file hệ thống — dễ
/// test và tách khỏi việc lưu/chia sẻ file (xem `core/utils/file_export.dart`).
class TransactionCsvExporter {
  const TransactionCsvExporter._();

  static const _header = [
    'Ngày',
    'Ví',
    'Loại giao dịch',
    'Danh mục',
    'Số tiền',
    'Đơn vị tiền',
    'Ghi chú',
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
  }) {
    final sorted = [...transactions]
      ..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

    final buffer = StringBuffer()
      // BOM để Excel nhận đúng file là UTF-8, không thì chữ có dấu hiện thành ký tự lạ.
      ..write('﻿')
      ..writeln(_row(_header));

    for (final t in sorted) {
      final walletName = walletNameById[t.walletId] ?? t.walletName ?? '';
      final categoryName =
          t.isTransfer ? '' : (categoryNameById[t.categoryId] ?? t.categoryName ?? '');

      buffer.writeln(_row([
        _formatDate(t.transactionDate),
        walletName,
        t.type.displayName,
        categoryName,
        _formatAmount(t),
        currencyByWalletId[t.walletId] ?? '',
        t.note ?? '',
      ]));
    }

    return buffer.toString();
  }

  static String _formatDate(DateTime date) {
    final local = date.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year}';
  }

  /// Âm cho khoản làm giảm số dư ví, khớp với `FinanceCalculator.balanceSign` — để cột
  /// số tiền cộng thẳng trong bảng tính ra đúng chiều tăng/giảm, không chỉ là độ lớn.
  static String _formatAmount(Transaction t) {
    final signed = t.amount * _balanceSign(t.type);

    // Không dùng dấu phân cách nghìn: "150.000" có dấu chấm dễ bị đọc nhầm thành số
    // thập phân khi mở CSV. Số nguyên thì bỏ hẳn phần thập phân cho gọn.
    return signed == signed.roundToDouble()
        ? signed.toStringAsFixed(0)
        : signed.toStringAsFixed(2);
  }

  static int _balanceSign(TransactionType type) => switch (type) {
        TransactionType.expense || TransactionType.transferOut || TransactionType.debtOut => -1,
        _ => 1,
      };

  static String _row(List<String> fields) => fields.map(_escape).join(',');

  static String _escape(String field) {
    final needsQuoting = field.contains(',') || field.contains('"') || field.contains('\n');
    if (!needsQuoting) return field;
    return '"${field.replaceAll('"', '""')}"';
  }
}

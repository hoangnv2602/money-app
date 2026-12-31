/// Chuyển ví và điều chỉnh số dư làm đổi số dư nhưng không phải thu hay chi.
enum ImportKind { normal, debt, transfer, adjustment }

/// Một dòng đọc được từ file, chưa gắn với ví hay danh mục nào.
class ImportRow {
  final int line;
  final DateTime date;

  /// Luôn dương; chiều tiền nằm ở [isOutgoing].
  final double amount;

  /// Null khi file không cho biết là thu hay chi.
  final bool? isOutgoing;
  final ImportKind kind;
  final String category;
  final String wallet;

  /// Rỗng khi file không ghi.
  final String currency;
  final String note;
  final String person;
  final DateTime? dueDate;

  const ImportRow({
    required this.line,
    required this.date,
    required this.amount,
    required this.isOutgoing,
    this.kind = ImportKind.normal,
    this.category = '',
    this.wallet = '',
    this.currency = '',
    this.note = '',
    this.person = '',
    this.dueDate,
  });
}

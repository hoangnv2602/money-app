/// Những gì đọc ra được từ một câu ghi nhanh.
class QuickEntry {
  /// 0 = chưa thấy số tiền.
  final double amount;
  final DateTime date;

  /// Phần còn lại sau khi bỏ số tiền và ngày, dùng làm ghi chú.
  final String note;

  /// Tên danh mục vay/nợ và tên người, khi câu có dạng "cho Lan vay".
  final String? debtCategory;
  final String? person;

  const QuickEntry({
    required this.amount,
    required this.date,
    required this.note,
    this.debtCategory,
    this.person,
  });
}

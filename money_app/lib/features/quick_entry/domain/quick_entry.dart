/// Những gì đọc ra được từ một câu ghi nhanh.
class QuickEntry {
  /// 0 = chưa thấy số tiền.
  final double amount;

  /// Những loại tiền mà ký hiệu người dùng gõ có thể chỉ: "\$" là đô la của nhiều nước. Rỗng = câu không nói loại tiền.
  final List<String> currencies;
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
    this.currencies = const [],
    this.debtCategory,
    this.person,
  });
}

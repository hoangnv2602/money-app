/// Cách ghi tiền, ngày, vay nợ và từ khoá danh mục của một thứ tiếng. Dữ liệu nằm ở `i18n/quick-entry/languages.json`,
/// bản web đọc cùng file đó.
class QuickEntryLanguage {
  final List<(String, String)> debts;
  final Map<String, num> scales;
  final String money;

  /// Biểu thức và số ngày lùi lại: "ayer" là 1.
  final List<List<Object>> days;

  /// Bắt đầu từ thứ Hai.
  final List<String> weekdays;

  /// Chữ đứng trước ngày, bỏ cùng với ngày: "el 14/3".
  final String before;
  final String lastBefore;
  final String lastAfter;
  final List<String> months;
  final String dangling;

  /// "1 250 €": nghìn cách nhau bằng dấu cách.
  final bool spaced;

  /// "14.3." là ngày 14 tháng 3.
  final bool dotted;

  /// Viết liền không dấu cách, như tiếng Nhật.
  final bool joined;
  final Map<String, List<String>> keywords;

  const QuickEntryLanguage({
    required this.debts,
    required this.scales,
    required this.money,
    required this.days,
    required this.weekdays,
    required this.dangling,
    required this.keywords,
    this.before = '',
    this.lastBefore = '',
    this.lastAfter = '',
    this.months = const [],
    this.spaced = false,
    this.dotted = false,
    this.joined = false,
  });
}

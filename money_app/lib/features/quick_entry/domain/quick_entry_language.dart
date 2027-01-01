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

  /// Viết liền không dấu cách, như tiếng Nhật, Hàn, Trung, Thái.
  final bool joined;

  /// Chữ dính sau ngày, bỏ cùng với ngày: "昨日の".
  final String dayTail;

  /// "上周三" là thứ Tư của tuần trước, không phải thứ Tư gần nhất.
  final String lastWeek;

  /// "március 14.": tháng đứng trước ngày.
  final bool monthFirst;

  /// Đưa tên người về dạng gốc: "Annának" bỏ đuôi còn "Anná", tên thật là "Anna".
  final List<List<String>> nameFix;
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
    this.dayTail = '',
    this.lastWeek = '',
    this.monthFirst = false,
    this.nameFix = const [],
  });
}

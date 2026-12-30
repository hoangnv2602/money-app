/// Ngày lịch — "15/9", không phải một thời điểm.
///
/// Server lưu ngày lịch là 00:00 UTC của đúng ngày đó. Quy đổi múi giờ như một thời điểm
/// bình thường (`toUtc()`) thì 15/9 lúc 00:00 giờ Việt Nam thành 14/9 lúc 17:00 UTC, và
/// ngân sách bị lùi mất một ngày. Hai hàm dưới giữ nguyên năm/tháng/ngày ở cả hai chiều.
class CalendarDate {
  const CalendarDate._();

  static String toWire(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).toIso8601String();

  /// Trả về 00:00 giờ máy của đúng ngày lịch mà server gửi.
  static DateTime parse(String value) {
    final utc = DateTime.parse(value).toUtc();
    return DateTime(utc.year, utc.month, utc.day);
  }

  static DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

  /// Số ngày từ [from] tới [to]. Đếm trên UTC để ngày đổi giờ mùa hè (23 hoặc 25 tiếng)
  /// không làm lệch một ngày.
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;
}

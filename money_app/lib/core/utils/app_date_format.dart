import 'package:intl/intl.dart';

import '../di/injection.dart';
import '../settings/date_format_cubit.dart';

/// Định dạng ngày theo thứ tự ngày/tháng/năm người dùng chọn ở Cài Đặt (mặc định
/// dd/MM/yyyy — xem [AppDatePattern]).
///
/// Chỉ dùng cho chỗ hiển thị ngày bằng số thuần (VD: "28/08/2026") — chỗ nào ghi thứ
/// hoặc tên tháng bằng chữ thì vẫn dùng `DateFormat` với locale hiện tại như cũ, không
/// thuộc phạm vi cài đặt này.
class AppDateFormat {
  AppDateFormat._();

  static AppDatePattern get _pattern =>
      sl.isRegistered<DateFormatCubit>() ? sl<DateFormatCubit>().state : AppDatePattern.dmySlash;

  static String date(DateTime value) => DateFormat(_pattern.pattern).format(value);

  /// Ngày và tháng, bỏ năm, giữ đúng thứ tự người dùng chọn: "28/08" hoặc "08/28".
  static String dayMonth(DateTime value) =>
      DateFormat(_pattern.pattern.replaceAll(RegExp(r'[-/]?yyyy[-/]?'), '')).format(value);

  /// Kèm thứ bằng chữ: "Thứ Sáu, 28/08/2026".
  static String weekdayDate(DateTime value, String languageCode) =>
      '${DateFormat('EEEE', languageCode).format(value)}, ${date(value)}';
}

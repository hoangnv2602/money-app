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

  static AppDatePattern get _pattern => sl<DateFormatCubit>().state;

  static String date(DateTime value) => DateFormat(_pattern.pattern).format(value);
}

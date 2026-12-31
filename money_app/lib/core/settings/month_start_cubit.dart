import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';

/// Ngày bắt đầu một tháng tài chính, cho người nhận lương ngày 25 muốn xem từ 25 tới 24.
///
/// Để ở một chỗ chung thay vì truyền qua từng lời gọi: hơn chục màn tự tính "tháng này", sót
/// một màn là hai màn cho hai con số khác nhau mà không báo lỗi gì.
class MonthStart {
  const MonthStart._();

  /// Tháng nào cũng có ngày 28; từ 29 trở đi thì tháng 2 không có.
  static const int max = 28;

  static int day = 1;

  /// Ngày đầu của tháng tài chính chứa [date]. Tháng gọi tên theo ngày này: 25/12 - 24/1 là
  /// tháng 12.
  static DateTime of(DateTime date) =>
      DateTime(date.year, date.day < day ? date.month - 1 : date.month, day);
}

/// Đổi ở Cài Đặt, lưu theo máy như `WeekStartCubit`.
class MonthStartCubit extends SafeCubit<int> {
  final SharedPreferences _prefs;

  MonthStartCubit(this._prefs) : super(_readSaved(_prefs)) {
    MonthStart.day = state;
  }

  static int _readSaved(SharedPreferences prefs) =>
      (prefs.getInt(StorageKeys.monthStartDay) ?? 1).clamp(1, MonthStart.max);

  Future<void> setDay(int day) async {
    MonthStart.day = day;
    emit(day);
    await _prefs.setInt(StorageKeys.monthStartDay, day);
  }
}

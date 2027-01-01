import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';
import '../locale/device_locale.dart';

enum WeekStartDay {
  monday,
  sunday;

  /// Giá trị `DateTime.weekday` (1=Thứ 2 ... 7=CN) của ngày này — dùng thẳng trong các
  /// phép tính lịch ở `TransactionPeriod`/`AppDatePickerDialog`.
  int get isoWeekday => this == WeekStartDay.monday ? DateTime.monday : DateTime.sunday;
}

/// Ngày bắt đầu tuần người dùng chọn ở Cài Đặt. Mặc định Thứ 2 — đúng hành vi app đã có
/// từ trước, xem lý do ở `TransactionPeriod._startOfUnit`.
///
/// Cấp app (đăng ký singleton), không phải cubit theo màn hình: đổi cài đặt này phải áp
/// dụng ngay cho sổ giao dịch, lịch chọn ngày và biểu đồ so sánh tuần đang mở, không chỉ
/// riêng màn Cài Đặt.
class WeekStartCubit extends SafeCubit<WeekStartDay> {
  final SharedPreferences _prefs;

  WeekStartCubit(this._prefs) : super(_readSaved(_prefs));

  static WeekStartDay _readSaved(SharedPreferences prefs) {
    final value = prefs.getString(StorageKeys.firstWeekday);
    const sundayFirst = {'US', 'CA', 'MX', 'BR', 'JP', 'KR', 'TW', 'HK', 'IN', 'PH', 'TH', 'ID', 'ZA', 'SA'};
    return switch (value) {
      'sunday' => WeekStartDay.sunday,
      null when sundayFirst.contains(DeviceLocale.country) => WeekStartDay.sunday,
      _ => WeekStartDay.monday,
    };
  }

  Future<void> setWeekStart(WeekStartDay day) async {
    emit(day);
    await _prefs.setString(StorageKeys.firstWeekday, day.name);
  }
}

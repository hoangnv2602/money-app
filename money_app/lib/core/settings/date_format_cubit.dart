import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';
import '../locale/device_locale.dart';

/// Định dạng ngày (thứ tự ngày/tháng/năm) khi hiển thị. Chỉ đổi cách viết con số —
/// những chỗ ghi thứ/tên tháng bằng chữ (VD: "Thứ Hai, 28 tháng 8") không thuộc phạm vi
/// này, xem `AppDateFormat`.
enum AppDatePattern {
  /// 28/08/2026 — mặc định của app từ trước tới nay.
  dmySlash,

  /// 28-08-2026
  dmyDash,

  /// 2026-08-28 — ISO 8601.
  ymd,

  /// 08/28/2026 — kiểu Mỹ.
  mdySlash;

  String get pattern => switch (this) {
        AppDatePattern.dmySlash => 'dd/MM/yyyy',
        AppDatePattern.dmyDash => 'dd-MM-yyyy',
        AppDatePattern.ymd => 'yyyy-MM-dd',
        AppDatePattern.mdySlash => 'MM/dd/yyyy',
      };
}

/// Cấp app (đăng ký singleton) — đổi định dạng ngày phải áp dụng ngay cho mọi màn hình
/// có hiện ngày, không chỉ màn Cài Đặt.
class DateFormatCubit extends SafeCubit<AppDatePattern> {
  final SharedPreferences _prefs;

  DateFormatCubit(this._prefs) : super(_readSaved(_prefs));

  static AppDatePattern _readSaved(SharedPreferences prefs) {
    final value = prefs.getString(StorageKeys.dateFormatPattern);
    return AppDatePattern.values.firstWhere(
      (pattern) => pattern.name == value,
      orElse: () => switch (DeviceLocale.country) {
        'US' => AppDatePattern.mdySlash,
        'JP' || 'KR' || 'CN' || 'TW' || 'CA' || 'SE' || 'HU' || 'LT' => AppDatePattern.ymd,
        _ => AppDatePattern.dmySlash,
      },
    );
  }

  Future<void> setPattern(AppDatePattern pattern) async {
    emit(pattern);
    await _prefs.setString(StorageKeys.dateFormatPattern, pattern.name);
  }
}

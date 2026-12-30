import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';

/// Cách hiển thị phần tóm tắt của mỗi kỳ trong sổ giao dịch.
enum OverviewDisplayMode {
  /// Tiền vào / Tiền ra — mặc định của app từ trước tới nay.
  moneyInOut,

  /// Số dư đầu kỳ / Số dư cuối kỳ.
  balance,
}

/// Cài đặt ở Cài Đặt → "Chế độ hiển thị Tổng quan". Cấp app (đăng ký singleton) vì màn
/// Cài Đặt và sổ giao dịch phải luôn đọc cùng một giá trị, đổi ở màn này phải thấy ngay
/// khi quay lại màn kia.
class OverviewDisplayModeCubit extends SafeCubit<OverviewDisplayMode> {
  final SharedPreferences _prefs;

  OverviewDisplayModeCubit(this._prefs) : super(_readSaved(_prefs));

  static OverviewDisplayMode _readSaved(SharedPreferences prefs) {
    final value = prefs.getString(StorageKeys.overviewDisplayMode);
    return value == 'balance' ? OverviewDisplayMode.balance : OverviewDisplayMode.moneyInOut;
  }

  Future<void> setMode(OverviewDisplayMode mode) async {
    emit(mode);
    await _prefs.setString(StorageKeys.overviewDisplayMode, mode.name);
  }
}

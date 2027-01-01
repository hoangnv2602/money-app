import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import '../cubit/safe_cubit.dart';
import '../locale/device_locale.dart';

/// Kiểu phân cách nghìn/thập phân khi hiển thị số tiền. Chọn qua `locale` của
/// [NumberFormat] — mỗi locale này chỉ mượn cách phân cách của nó, đơn vị tiền vẫn tự
/// đặt riêng (xem `AppMoneyFormat`), không phải đổi hẳn sang tiền tệ của locale đó.
enum DecimalSeparatorStyle {
  /// 1,999.95 — kiểu Anh/Mỹ: phẩy ngăn nghìn, chấm ngăn thập phân.
  commaThousandDotDecimal,

  /// 1.999,95 — kiểu Việt Nam/châu Âu: chấm ngăn nghìn, phẩy ngăn thập phân. Mặc định
  /// của app từ trước tới nay.
  dotThousandCommaDecimal;

  String get numberFormatLocale => switch (this) {
        DecimalSeparatorStyle.commaThousandDotDecimal => 'en_US',
        DecimalSeparatorStyle.dotThousandCommaDecimal => 'vi_VN',
      };
}

/// Cách đánh dấu số âm (chi tiêu) khi hiển thị.
enum NegativeAmountStyle {
  /// "-50.000" — chỉ dựa vào màu chữ đỏ/xanh đã có sẵn ở nơi hiển thị, không thêm gì.
  defaultColor,

  /// "+50.000" / "-50.000" — luôn kèm dấu, kể cả số dương.
  plusMinusSign,

  /// "(50.000)" — kiểu kế toán, số âm bọc trong ngoặc đơn thay vì dấu trừ.
  parentheses,
}

/// Toàn bộ tuỳ chọn hiển thị số tiền, gộp lại thành một state duy nhất cho
/// [MoneyFormatCubit] — xem màn "Kiểu hiển thị số tiền" ở Cài Đặt.
class MoneyDisplayOptions {
  final DecimalSeparatorStyle separatorStyle;
  final NegativeAmountStyle negativeStyle;

  /// Rút gọn số lớn, ví dụ 2.300.000 → "2,3 triệu".
  final bool abbreviate;

  /// Có gắn đơn vị tiền (₫, USD...) sau số hay không.
  final bool showCurrencyUnit;

  /// True: luôn hiện phần thập phân dù bằng 0 (19.00). False: bỏ phần thập phân khi
  /// nó bằng 0, chỉ giữ lại khi số tiền có lẻ thật (19, nhưng vẫn hiện 19.5).
  final bool alwaysShowDecimals;

  const MoneyDisplayOptions({
    this.separatorStyle = DecimalSeparatorStyle.dotThousandCommaDecimal,
    this.negativeStyle = NegativeAmountStyle.defaultColor,
    this.abbreviate = false,
    this.showCurrencyUnit = true,
    this.alwaysShowDecimals = false,
  });

  MoneyDisplayOptions copyWith({
    DecimalSeparatorStyle? separatorStyle,
    NegativeAmountStyle? negativeStyle,
    bool? abbreviate,
    bool? showCurrencyUnit,
    bool? alwaysShowDecimals,
  }) {
    return MoneyDisplayOptions(
      separatorStyle: separatorStyle ?? this.separatorStyle,
      negativeStyle: negativeStyle ?? this.negativeStyle,
      abbreviate: abbreviate ?? this.abbreviate,
      showCurrencyUnit: showCurrencyUnit ?? this.showCurrencyUnit,
      alwaysShowDecimals: alwaysShowDecimals ?? this.alwaysShowDecimals,
    );
  }
}

/// Cấp app (đăng ký singleton) — đổi cài đặt phải áp dụng ngay cho mọi màn hình có hiện
/// số tiền, không chỉ màn Cài Đặt.
class MoneyFormatCubit extends SafeCubit<MoneyDisplayOptions> {
  final SharedPreferences _prefs;

  MoneyFormatCubit(this._prefs) : super(_readSaved(_prefs));

  static MoneyDisplayOptions _readSaved(SharedPreferences prefs) {
    return MoneyDisplayOptions(
      separatorStyle: _readSeparatorStyle(prefs),
      negativeStyle: NegativeAmountStyle.values.firstWhere(
        (s) => s.name == prefs.getString(StorageKeys.moneyNegativeStyle),
        orElse: () => NegativeAmountStyle.defaultColor,
      ),
      abbreviate: prefs.getBool(StorageKeys.moneyAbbreviate) ?? false,
      showCurrencyUnit: prefs.getBool(StorageKeys.moneyShowCurrencyUnit) ?? true,
      alwaysShowDecimals: prefs.getBool(StorageKeys.moneyAlwaysShowDecimals) ?? false,
    );
  }

  /// Bản cũ chỉ có ba giá trị `dotThousand`/`commaThousand`/`spaceThousand` (locale
  /// chấm/phẩy/cách). Đổi tên enum thì vẫn phải đọc được giá trị máy người dùng đã lưu
  /// từ trước, nên ánh xạ tên cũ sang enum mới thay vì để rơi về mặc định.
  static DecimalSeparatorStyle _readSeparatorStyle(SharedPreferences prefs) {
    final value = prefs.getString(StorageKeys.moneyDisplayStyle);
    return switch (value) {
      'commaThousand' => DecimalSeparatorStyle.commaThousandDotDecimal,
      'dotThousand' || 'spaceThousand' => DecimalSeparatorStyle.dotThousandCommaDecimal,
      _ => DecimalSeparatorStyle.values.firstWhere(
          (s) => s.name == value,
          orElse: _ofDevice,
        ),
    };
  }

  static DecimalSeparatorStyle _ofDevice() {
    final MapEntry(key: language, value: country) =
        MapEntry(DeviceLocale.current.languageCode, DeviceLocale.country);
    final symbols = numberFormatSymbols['${language}_$country'] ?? numberFormatSymbols[language];
    return symbols is NumberSymbols && symbols.DECIMAL_SEP == ','
        ? DecimalSeparatorStyle.dotThousandCommaDecimal
        : DecimalSeparatorStyle.commaThousandDotDecimal;
  }

  Future<void> setSeparatorStyle(DecimalSeparatorStyle style) async {
    emit(state.copyWith(separatorStyle: style));
    await _prefs.setString(StorageKeys.moneyDisplayStyle, style.name);
  }

  Future<void> setNegativeStyle(NegativeAmountStyle style) async {
    emit(state.copyWith(negativeStyle: style));
    await _prefs.setString(StorageKeys.moneyNegativeStyle, style.name);
  }

  Future<void> setAbbreviate(bool value) async {
    emit(state.copyWith(abbreviate: value));
    await _prefs.setBool(StorageKeys.moneyAbbreviate, value);
  }

  Future<void> setShowCurrencyUnit(bool value) async {
    emit(state.copyWith(showCurrencyUnit: value));
    await _prefs.setBool(StorageKeys.moneyShowCurrencyUnit, value);
  }

  Future<void> setAlwaysShowDecimals(bool value) async {
    emit(state.copyWith(alwaysShowDecimals: value));
    await _prefs.setBool(StorageKeys.moneyAlwaysShowDecimals, value);
  }
}

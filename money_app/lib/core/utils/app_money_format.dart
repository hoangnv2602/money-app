import 'package:intl/intl.dart';

import '../di/injection.dart';
import '../locale/app_text.dart';
import '../settings/money_format_cubit.dart';
import 'device_currency.dart';

/// Định dạng số tiền theo toàn bộ tuỳ chọn người dùng chọn ở Cài Đặt → Kiểu hiển thị số
/// tiền (xem [MoneyDisplayOptions]): phân cách nghìn/thập phân, rút gọn số lớn, có/không
/// đơn vị tiền, luôn hiện thập phân hay không, và cách đánh dấu số âm.
///
/// Gom về một chỗ thay cho mỗi màn hình tự dựng `NumberFormat` riêng: trước đây có 18
/// file làm vậy, đổi cài đặt thì phải sửa lại từng nơi mà rất dễ bỏ sót.
class AppMoneyFormat {
  AppMoneyFormat._();

  static MoneyDisplayOptions get _options => sl<MoneyFormatCubit>().state;

  /// Số tiền kèm đơn vị, ví dụ "1.234.567 đ". [currencyCode] rỗng thì không gắn đơn vị
  /// dù `showCurrencyUnit` đang bật — chỗ gọi không biết loại tiền (ví đang xem gộp)
  /// thì không nên tự bịa một đơn vị.
  static String currency(double amount, String currencyCode) {
    final body = decimal(amount);

    if (!_options.showCurrencyUnit || currencyCode.isEmpty) return body;

    final unit = currencyCode == 'VND' ? 'đ' : currencyCode;
    return leftToRight('$body $unit');
  }

  /// Giữa câu viết từ phải sang trái (Ả Rập, Do Thái), dấu trừ và đơn vị tiền bị đảo chỗ: "-50 USD" thành "USD 50-".
  static String leftToRight(String text) =>
      Bidi.isRtlLanguage(appText.localeName) ? '\u2066$text\u2069' : text;

  /// Số trung bình. Tiền đồng, yên... không có phần lẻ, mà phép chia thì gần như luôn ra số lẻ.
  static String average(double amount, String currencyCode) =>
      currency(DeviceCurrency.hasDecimals(currencyCode) ? amount : amount.roundToDouble(), currencyCode);

  /// Không kèm đơn vị tiền — dùng cho ô nhập số, gợi ý số tiền, tổng không cần nói rõ
  /// loại tiền ngay tại chỗ hiển thị.
  static String decimal(double amount) {
    final isNegative = amount < 0;
    final (scaled, suffix) = _abbreviate(amount.abs());

    // 4,5 đô viết là 4,50; số đã rút gọn (2,3 triệu) thì không.
    final hasCents = (scaled * 100).round() % 100 != 0;
    final format = NumberFormat.decimalPattern(_options.separatorStyle.numberFormatLocale)
      ..maximumFractionDigits = 2
      ..minimumFractionDigits = _options.alwaysShowDecimals || (suffix.isEmpty && hasCents) ? 2 : 0;

    return _applySign(isNegative, format.format(scaled) + suffix);
  }

  /// Số tiền của một khoản thu/chi, luôn có dấu cho biết tiền vào hay ra. [amount] là số
  /// dương như API lưu, chiều do [positive] quyết định.
  ///
  /// Đừng tự ghép '+'/'-' trước [currency]: khi bật kiểu "+/-" thì hàm đó đã tự thêm '+',
  /// ghép tay ra "-+50.000 đ".
  static String signed(double amount, String currencyCode, {required bool positive}) {
    final magnitude = amount.abs();
    if (magnitude == 0) return currency(0, currencyCode).replaceFirst('+', '');
    if (!positive) return currency(-magnitude, currencyCode);

    final text = currency(magnitude, currencyCode);
    return _options.negativeStyle == NegativeAmountStyle.defaultColor ? leftToRight('+$text') : text;
  }

  /// Rút gọn số lớn khi bật `abbreviate`, ví dụ 2.300.000 → (2.3, " triệu"). Không rút
  /// gọn thì trả về nguyên số và hậu tố rỗng.
  static (double, String) _abbreviate(double absAmount) {
    if (!_options.abbreviate) return (absAmount, '');

    if (absAmount >= 1e9) return (absAmount / 1e9, _billionSuffix);
    if (absAmount >= 1e6) return (absAmount / 1e6, _millionSuffix);
    return (absAmount, '');
  }

  /// Hậu tố rút gọn: chữ tiếng Việt cần khoảng trắng phía trước ("2,3 triệu"), còn "M"/"B" dùng
  /// chung cho các thứ tiếng khác thì dính liền số ("2.3M").
  static bool get _isVietnamese => appText.localeName == 'vi';
  static String get _millionSuffix => _isVietnamese ? ' triệu' : 'M';
  static String get _billionSuffix => _isVietnamese ? ' tỷ' : 'B';

  static String _applySign(bool isNegative, String magnitude) {
    return switch (_options.negativeStyle) {
      NegativeAmountStyle.defaultColor => isNegative ? '-$magnitude' : magnitude,
      NegativeAmountStyle.plusMinusSign => isNegative ? '-$magnitude' : '+$magnitude',
      NegativeAmountStyle.parentheses => isNegative ? '($magnitude)' : magnitude,
    };
  }
}

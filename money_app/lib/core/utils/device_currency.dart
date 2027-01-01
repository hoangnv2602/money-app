import 'dart:ui';
import '../locale/device_locale.dart';

/// Loại tiền đoán theo nước cài trên máy, cho người dùng chưa có ví nào. Có ví rồi thì lấy theo ví mặc định
/// (`FinanceService.resolveCurrency`).
class DeviceCurrency {
  const DeviceCurrency._();

  static const _euro = {
    'AT', 'BE', 'BG', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'IE', 'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PT',
    'SI', 'SK',
  };

  /// Trùng với danh sách ở `CurrencySeeder` bên api/; nước dùng loại tiền khác thì lấy USD.
  static const _byCountry = {
    'VN': 'VND', 'GB': 'GBP', 'JP': 'JPY', 'KR': 'KRW', 'CN': 'CNY', 'TW': 'TWD', 'HK': 'HKD', 'SG': 'SGD',
    'TH': 'THB', 'MY': 'MYR', 'ID': 'IDR', 'PH': 'PHP', 'IN': 'INR', 'AU': 'AUD', 'NZ': 'NZD', 'CA': 'CAD',
    'CH': 'CHF', 'LI': 'CHF', 'SE': 'SEK', 'NO': 'NOK', 'DK': 'DKK', 'PL': 'PLN', 'CZ': 'CZK', 'TR': 'TRY',
    'AE': 'AED', 'SA': 'SAR', 'ZA': 'ZAR', 'BR': 'BRL', 'MX': 'MXN',
    'RU': 'RUB', 'UA': 'UAH', 'HU': 'HUF', 'RO': 'RON', 'RS': 'RSD', 'IL': 'ILS',
    'EG': 'EGP', 'AR': 'ARS', 'CL': 'CLP', 'CO': 'COP', 'PE': 'PEN',
  };

  static String get code => of(DeviceLocale.current);

  static String of(Locale locale) {
    final country = locale.countryCode?.toUpperCase();
    // Trình duyệt thường chỉ báo "vi", không kèm nước.
    if (country == null || country.isEmpty) return locale.languageCode == 'vi' ? 'VND' : 'USD';
    return _euro.contains(country) ? 'EUR' : _byCountry[country] ?? 'USD';
  }

  /// Loại tiền không dùng phần lẻ: chia trung bình ra "1.234,56 đ" thì không ai trả được.
  static bool hasDecimals(String code) => !const {'VND', 'JPY', 'KRW', 'IDR', 'CLP'}.contains(code);

  /// [primary] đứng đầu, còn lại theo bảng chữ cái.
  static int compare(String a, String b, String primary) {
    if (a == b) return 0;
    if (a == primary) return -1;
    if (b == primary) return 1;
    return a.compareTo(b);
  }
}

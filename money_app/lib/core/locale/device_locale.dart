import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Ngôn ngữ và nước cài trên máy. Mọi mặc định theo vùng (ngôn ngữ, loại tiền, cách viết ngày và số) lấy từ đây.
class DeviceLocale {
  const DeviceLocale._();

  /// Máy chạy test luôn báo en_US, nên test đặt giá trị này để không phụ thuộc máy.
  @visibleForTesting
  static Locale? override;

  static Locale get current => override ?? PlatformDispatcher.instance.locale;

  static String get country {
    final code = current.countryCode?.toUpperCase() ?? '';
    // Trình duyệt thường chỉ báo "vi" hoặc "en", không kèm nước.
    return code.isNotEmpty ? code : (current.languageCode == 'vi' ? 'VN' : 'US');
  }
}

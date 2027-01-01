import 'dart:async';
import 'dart:ui';

import 'package:money_app/core/locale/device_locale.dart';

/// Máy chạy test luôn báo en_US; phần lớn bộ thử viết cho người dùng ở Việt Nam.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  DeviceLocale.override = const Locale('vi', 'VN');
  await testMain();
}

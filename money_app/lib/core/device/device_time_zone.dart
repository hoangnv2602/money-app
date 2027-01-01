import 'package:flutter_timezone/flutter_timezone.dart';

/// Tên IANA của múi giờ trên máy, ví dụ "Asia/Ho_Chi_Minh". Null khi không đọc được: server sẽ tự chọn,
/// còn hơn là chặn mọi request.
Future<String?> deviceTimeZone() async {
  try {
    return (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    return null;
  }
}

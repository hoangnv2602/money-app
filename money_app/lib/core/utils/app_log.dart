import 'package:flutter/foundation.dart';

/// Nơi duy nhất báo kết quả một thao tác cho lập trình viên.
///
/// Trước đây mỗi màn hình tự gọi `showSnackBar`. Snackbar tự tắt sau vài giây, cắt cụt
/// thông điệp dài, và chồng lên nội dung — đúng lúc cần đọc kỹ một lỗi thì nó đã biến
/// mất. Nay mọi thông báo đi ra debug console, đọc lại được bao nhiêu lần cũng được và
/// giữ nguyên toàn văn.
///
/// Gom về một chỗ chứ không rải `debugPrint` khắp nơi: muốn đổi cách hiển thị (bật lại
/// snackbar, thêm toast, đẩy sang dịch vụ ghi log) thì chỉ sửa ở đây.
class AppLog {
  const AppLog._();

  /// Thao tác thành công.
  static void info(String message) => _write('INFO', message);

  /// Thao tác hỏng. [error] là ngoại lệ gốc, in nguyên văn để không mất chi tiết.
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _write('LỖI', error == null ? message : '$message | $error');

    // Chỉ in stack khi có: stack của lỗi mạng thường dài mà không nói thêm gì.
    if (stackTrace != null) debugPrint(stackTrace.toString());
  }

  static void _write(String level, String message) {
    // debugPrint chứ không phải print: nó tự giới hạn tốc độ nên log dài không bị
    // Android cắt mất khúc giữa. Bản release tự bỏ qua.
    debugPrint('[$level] $message');
  }
}

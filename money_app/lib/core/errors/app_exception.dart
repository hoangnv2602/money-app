import 'package:dio/dio.dart';

import '../../features/device/domain/entities/customer_device.dart';

/// Lỗi duy nhất mà tầng data ném ra, và `message` luôn là tiếng Việt hiển thị
/// thẳng cho người dùng được.
///
/// Trước đây cubit emit `e.toString()` vào state lỗi, nên người dùng nhìn thấy
/// `DioException [bad response]: ...` trong khi API đã trả sẵn `error.message`
/// bằng tiếng Việt ngay trong body.
class AppException implements Exception {
  /// Thông điệp tiếng Việt, hiển thị được cho người dùng.
  final String message;

  final int? statusCode;

  /// Mã máy đọc được từ API (`FORBIDDEN`, `NOT_FOUND`, `VALIDATION_ERROR`...).
  /// Dùng để phân nhánh xử lý, đừng hiển thị.
  final String? code;

  /// Không tới được server, nên thao tác chưa bị từ chối và gửi lại sau vẫn được.
  final bool isOffline;

  const AppException(this.message, {this.statusCode, this.code, this.isOffline = false});

  /// Quy mọi loại lỗi về một kiểu. Gọi được với bất cứ thứ gì `catch` bắt được.
  factory AppException.from(Object error) => switch (error) {
        AppException e => e,
        DioException e => AppException._fromDio(e),
        _ => const AppException('Đã xảy ra lỗi không mong muốn. Vui lòng thử lại.'),
      };

  /// Mã lỗi báo tài khoản đã dùng hết số thiết bị của gói.
  static const deviceLimitReachedCode = 'DEVICE_LIMIT_REACHED';

  /// Thao tác cần email đã xác minh; màn hình nên mở luôn chỗ nhập mã.
  static const emailNotVerifiedCode = 'EMAIL_NOT_VERIFIED';

  /// Chức năng cần gói cao hơn.
  static const planLimitCode = 'PLAN_LIMIT_REACHED';

  bool get isEmailNotVerified => code == emailNotVerifiedCode;

  factory AppException._fromDio(DioException error) {
    final status = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(
          'Kết nối tới máy chủ quá lâu. Kiểm tra mạng rồi thử lại.',
          statusCode: status,
          isOffline: true,
        );
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return AppException(
          'Không kết nối được tới máy chủ. Kiểm tra mạng rồi thử lại.',
          statusCode: status,
          isOffline: true,
        );
      case DioExceptionType.cancel:
        return AppException('Yêu cầu đã bị huỷ.', statusCode: status);
      case DioExceptionType.badCertificate:
        return AppException('Kết nối tới máy chủ không an toàn.', statusCode: status);
      case DioExceptionType.badResponse:
        break;
    }

    // Lỗi từ API luôn có vỏ { success, error: { code, message } } và message viết
    // tiếng Việt sẵn cho người dùng. Interceptor bóc vỏ chỉ chạy cho response thành
    // công, nên ở đây body vẫn còn nguyên lớp vỏ.
    final body = error.response?.data;
    if (body is Map) {
      final apiError = body['error'];
      if (apiError is Map) {
        final code = apiError['code'] as String?;
        final message = apiError['message'];

        // Hết hạn mức thiết bị: danh sách thiết bị đi kèm ngay trong lỗi, vì lúc này
        // app chưa có token để gọi GET /api/devices mà xem.
        if (code == deviceLimitReachedCode) {
          return DeviceLimitException(
            message is String && message.isNotEmpty
                ? message
                : 'Bạn đã dùng hết số thiết bị của gói.',
            statusCode: status,
            maxDevices: apiError['maxDevices'] as int? ?? 0,
            devices: ((apiError['devices'] as List<dynamic>?) ?? const [])
                .map((e) => CustomerDevice.fromJson(e as Map<String, dynamic>))
                .toList(),
          );
        }

        if (message is String && message.isNotEmpty) {
          return AppException(message, statusCode: status, code: code);
        }
      }
    }

    return AppException(_fallbackFor(status), statusCode: status);
  }

  static String _fallbackFor(int? status) => switch (status) {
        400 => 'Dữ liệu gửi lên không hợp lệ.',
        401 => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        403 => 'Bạn không có quyền thực hiện thao tác này.',
        404 => 'Không tìm thấy dữ liệu.',
        409 => 'Dữ liệu đã tồn tại.',
        _ => 'Máy chủ đang gặp sự cố. Vui lòng thử lại sau.',
      };

  /// Trả về `message` để bất kỳ chỗ nào còn nội suy lỗi vào chuỗi cũng ra
  /// tiếng Việt thay vì chuỗi debug của Dio.
  @override
  String toString() => message;
}

/// Đăng nhập bị chặn vì đã đủ số thiết bị của gói.
///
/// Mang theo danh sách thiết bị để màn đăng nhập hỏi ngay "đăng xuất cái nào" — người
/// dùng chưa có token nên không tự gọi được `GET /api/devices`.
class DeviceLimitException extends AppException {
  final int maxDevices;
  final List<CustomerDevice> devices;

  const DeviceLimitException(
    super.message, {
    super.statusCode,
    required this.maxDevices,
    required this.devices,
  }) : super(code: AppException.deviceLimitReachedCode);
}

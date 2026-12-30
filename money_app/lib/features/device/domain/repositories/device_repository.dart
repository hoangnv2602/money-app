import '../entities/device_list.dart';

abstract class DeviceRepository {
  /// Thiết bị đang đăng nhập của chính người dùng, kèm hạn mức theo gói.
  Future<DeviceList> getDevices();

  /// Đăng xuất một thiết bị từ xa. Thiết bị đó mất luôn refresh token.
  Future<void> revokeDevice(String id);

  /// Cập nhật token nhận push cho thiết bị này.
  Future<void> updateFcmToken(String? fcmToken);
}

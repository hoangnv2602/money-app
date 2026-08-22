import '../../../../core/device/device_identity.dart';
import '../../../../core/network/api_service.dart';
import '../../domain/entities/device_list.dart';

abstract class DeviceRemoteDataSource {
  Future<DeviceList> getDevices();
  Future<void> revokeDevice(String id);
  Future<void> updateFcmToken(String? fcmToken);
}

class DeviceRemoteDataSourceImpl implements DeviceRemoteDataSource {
  final ApiService _apiService;
  final DeviceIdentity _deviceIdentity;

  DeviceRemoteDataSourceImpl(this._apiService, this._deviceIdentity);

  @override
  Future<DeviceList> getDevices() async {
    // Gửi kèm deviceId để server đánh dấu dòng nào là thiết bị này — access token
    // không mang id thiết bị nên server không tự suy ra được.
    final response = await _apiService.get(
      '/devices',
      queryParameters: {'deviceId': await _deviceIdentity.deviceId()},
    );
    return DeviceList.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> revokeDevice(String id) => _apiService.delete('/devices/$id');

  @override
  Future<void> updateFcmToken(String? fcmToken) async {
    await _apiService.put(
      '/devices/fcm-token',
      data: {
        'deviceId': await _deviceIdentity.deviceId(),
        'fcmToken': fcmToken ?? '',
      },
    );
  }
}

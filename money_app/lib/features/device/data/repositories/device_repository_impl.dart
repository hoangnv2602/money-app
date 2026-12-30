import '../../domain/entities/device_list.dart';
import '../../domain/repositories/device_repository.dart';
import '../datasources/device_remote_datasource.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceRemoteDataSource _remoteDataSource;

  DeviceRepositoryImpl(this._remoteDataSource);

  @override
  Future<DeviceList> getDevices() => _remoteDataSource.getDevices();

  @override
  Future<void> revokeDevice(String id) => _remoteDataSource.revokeDevice(id);

  @override
  Future<void> updateFcmToken(String? fcmToken) =>
      _remoteDataSource.updateFcmToken(fcmToken);
}

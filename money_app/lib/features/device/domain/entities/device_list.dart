import 'customer_device.dart';

/// Trùng với `DeviceListDto` bên api/.
class DeviceList {
  final List<CustomerDevice> devices;

  /// Hạn mức theo gói đang hiệu lực, để hiện "2/3 thiết bị".
  final int maxDevices;

  const DeviceList({required this.devices, required this.maxDevices});

  factory DeviceList.fromJson(Map<String, dynamic> json) => DeviceList(
        devices: ((json['devices'] as List<dynamic>?) ?? const [])
            .map((e) => CustomerDevice.fromJson(e as Map<String, dynamic>))
            .toList(),
        maxDevices: json['maxDevices'] as int? ?? 0,
      );

  bool get isFull => devices.length >= maxDevices;
}

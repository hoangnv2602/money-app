import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/bank_notification.dart';

/// Cầu nối tới `BankNotificationService.kt`. Thông báo nằm nguyên trên máy, không gửi đi đâu.
class BankNotificationDataSource {
  static const _channel = MethodChannel('supper_app/bank_notifications');

  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final _changes = StreamController<void>.broadcast();

  /// Bắn khi vừa giữ thêm một thông báo trong lúc app đang mở.
  Stream<void> get changes {
    if (isSupported) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'changed') _changes.add(null);
      });
    }
    return _changes.stream;
  }

  Future<List<BankNotification>> getAll() async {
    if (!isSupported) return const [];
    final items = await _channel.invokeListMethod<Map<dynamic, dynamic>>('list') ?? const [];
    return [
      for (final item in items)
        BankNotification(
          id: item['id'] as String,
          packageName: item['packageName'] as String,
          title: item['title'] as String,
          text: item['text'] as String,
          postedAt: DateTime.fromMillisecondsSinceEpoch(item['postedAt'] as int),
        ),
    ];
  }

  Future<void> remove(List<String> ids) async {
    if (isSupported && ids.isNotEmpty) await _channel.invokeMethod<void>('remove', ids);
  }

  Future<bool> isOn() async =>
      isSupported && (await _channel.invokeMethod<bool>('isOn') ?? false);

  Future<void> turnOn() async {
    if (isSupported) await _channel.invokeMethod<void>('turnOn');
  }

  /// Tắt và xoá mọi thông báo đã giữ. Gọi cả khi đăng xuất: chúng là của người dùng cũ.
  Future<void> turnOff() async {
    if (isSupported) await _channel.invokeMethod<void>('turnOff');
  }
}

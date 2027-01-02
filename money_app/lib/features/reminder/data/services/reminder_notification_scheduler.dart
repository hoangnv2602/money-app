import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/utils/app_log.dart';
import '../../domain/entities/reminder.dart';
import '../../../../core/locale/app_text.dart';

/// Phần của plugin mà bộ đặt lịch cần, tách ra để test không phải chạm tới máy thật.
abstract class ReminderAlarms {
  /// Hỏi quyền hiện thông báo; false = người dùng không cho.
  Future<bool> requestPermission();

  Future<void> schedule({
    required int id,
    required String title,
    String? body,
    required DateTime at,
    required String payload,
  });

  /// Huỷ các lịch chưa tới giờ; thông báo đang nằm trên màn hình thì để nguyên.
  Future<void> cancelPending();
}

/// Đặt sẵn lịch báo trên máy cho các nhắc nhở sắp tới, nên tới giờ là báo dù đang mất
/// mạng hay app đã đóng.
class ReminderNotificationScheduler {
  /// iOS chỉ giữ 64 lịch chưa tới giờ và lặng lẽ bỏ phần dư. Lần mở app sau sẽ đặt tiếp.
  static const int maxScheduled = 50;

  final ReminderAlarms _alarms;
  final FutureOr<bool> Function() _isEnabled;
  final DateTime Function() _clock;

  /// Các lượt phải nối đuôi nhau: lượt sau huỷ lịch trong lúc lượt trước còn đang đặt thì
  /// sót lại lịch của nhắc nhở đã xoá.
  Future<void> _queue = Future.value();

  ReminderNotificationScheduler(
    this._alarms, {
    required FutureOr<bool> Function() isEnabled,
    DateTime Function()? clock,
  })  : _isEnabled = isEnabled,
        _clock = clock ?? DateTime.now;

  /// Đặt lại toàn bộ lịch theo danh sách mới nhất.
  Future<void> sync(List<Reminder> reminders) => _enqueue(() async {
        // Huỷ cả khi không đặt nữa: máy vừa nhận được push mà còn lịch cũ thì báo hai lần.
        await _alarms.cancelPending();
        if (!await _isEnabled()) return;

        final now = _clock();
        final upcoming = reminders
            .where((r) => r.isPending && r.remindAt.isAfter(now))
            .toList()
          ..sort((a, b) => a.remindAt.compareTo(b.remindAt));

        // Chỉ xin quyền khi thật sự có việc để báo.
        if (upcoming.isEmpty || !await _alarms.requestPermission()) return;

        for (final reminder in upcoming.take(maxScheduled)) {
          await _alarms.schedule(
            id: notificationId(reminder.id),
            title: reminder.title,
            body: reminder.message,
            at: reminder.remindAt,
            payload: jsonEncode({'type': 'reminder', 'relatedId': reminder.id}),
          );
        }
      });

  /// Đăng xuất thì máy không được báo tiếp việc của người vừa rời đi.
  Future<void> cancelAll() => _enqueue(_alarms.cancelPending);

  /// Lỗi đặt lịch không được làm hỏng việc tải hay lưu nhắc nhở.
  Future<void> _enqueue(Future<void> Function() job) => _queue = _queue.then((_) async {
        try {
          await job();
        } catch (e, stackTrace) {
          AppLog.error('Không đặt được lịch nhắc nhở trên máy', e, stackTrace);
        }
      });

  /// Plugin đòi id số nguyên 32 bit. Tự băm vì `String.hashCode` không hứa giữ nguyên
  /// giữa các lần chạy.
  @visibleForTesting
  static int notificationId(String reminderId) {
    var hash = 0;
    for (final unit in reminderId.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash;
  }
}

class LocalReminderAlarms implements ReminderAlarms {
  final FlutterLocalNotificationsPlugin _plugin;

  LocalReminderAlarms(this._plugin);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> requestPermission() async {
    if (_android case final android?) {
      return await android.requestNotificationsPermission() ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    return await ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    String? body,
    required DateTime at,
    required String payload,
  }) async {
    // Android 14 trở lên không tự cho báo đúng phút; khi đó dùng kiểu gần đúng, trễ vài
    // phút, thay vì bắt người dùng vào Cài đặt cấp thêm quyền.
    final exact = await _android?.canScheduleExactNotifications() ?? false;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      // Mốc UTC là đúng một thời điểm tuyệt đối, khỏi phải nạp dữ liệu múi giờ của máy.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          appText.reminders,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }

  @override
  Future<void> cancelPending() async {
    if (!kIsWeb) await _plugin.cancelAllPendingNotifications();
  }
}

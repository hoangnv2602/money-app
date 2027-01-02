import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/features/reminder/data/services/reminder_notification_scheduler.dart';
import 'package:money_app/features/reminder/domain/entities/reminder.dart';

class _FakeAlarms implements ReminderAlarms {
  final Map<int, String> pending = {};
  bool allowed = true;
  bool broken = false;
  int permissionAsked = 0;

  @override
  Future<bool> requestPermission() async {
    permissionAsked++;
    return allowed;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    String? body,
    required DateTime at,
    required String payload,
  }) async {
    if (broken) throw StateError('hỏng');
    await Future<void>.delayed(Duration.zero);
    pending[id] = title;
  }

  @override
  Future<void> cancelPending() async => pending.clear();
}

void main() {
  final now = DateTime(2026, 12, 30, 9);
  late _FakeAlarms alarms;
  late ReminderNotificationScheduler scheduler;
  var enabled = true;

  Reminder reminder(String id, Duration after, {bool done = false, bool active = true}) =>
      Reminder(id: id, title: id, remindAt: now.add(after), isSent: done, isActive: active);

  setUp(() {
    enabled = true;
    alarms = _FakeAlarms();
    scheduler = ReminderNotificationScheduler(alarms, isEnabled: () => enabled, clock: () => now);
  });

  test('chỉ đặt lịch cho việc còn phải làm và chưa tới giờ', () async {
    await scheduler.sync([
      reminder('sắp tới', const Duration(hours: 1)),
      reminder('đã xong', const Duration(hours: 1), done: true),
      reminder('đã tắt', const Duration(hours: 1), active: false),
      reminder('quá giờ', const Duration(hours: -1)),
    ]);

    expect(alarms.pending.values, ['sắp tới']);
  });

  test('nhắc nhở bị xoá thì lịch cũ cũng mất', () async {
    await scheduler.sync([reminder('a', const Duration(hours: 1))]);
    await scheduler.sync([reminder('b', const Duration(hours: 1))]);

    expect(alarms.pending.values, ['b']);
  });

  test('hai lượt gọi chồng nhau thì danh sách sau cùng thắng', () async {
    await Future.wait([
      scheduler.sync([for (var i = 1; i < 9; i++) reminder('cũ $i', Duration(hours: i))]),
      scheduler.sync([reminder('mới', const Duration(hours: 1))]),
    ]);

    expect(alarms.pending.values, ['mới']);
  });

  test('nhiều quá mức hệ điều hành giữ được thì ưu tiên việc gần nhất', () async {
    await scheduler.sync([for (var i = 80; i > 0; i--) reminder('$i', Duration(hours: i))]);

    expect(alarms.pending, hasLength(ReminderNotificationScheduler.maxScheduled));
    expect(alarms.pending.values, contains('1'));
    expect(alarms.pending.values, isNot(contains('80')));
  });

  test('không có gì để báo thì không xin quyền', () async {
    await scheduler.sync([reminder('quá giờ', const Duration(hours: -1))]);
    expect(alarms.permissionAsked, 0);
  });

  test('bị từ chối quyền thì không đặt', () async {
    alarms.allowed = false;
    await scheduler.sync([reminder('a', const Duration(hours: 1))]);
    expect(alarms.pending, isEmpty);
  });

  test('đặt lịch lỗi không ném ra ngoài, lượt sau vẫn chạy', () async {
    alarms.broken = true;
    await scheduler.sync([reminder('a', const Duration(hours: 1))]);
    alarms.broken = false;
    await scheduler.sync([reminder('a', const Duration(hours: 1))]);

    expect(alarms.pending.values, ['a']);
  });

  test('máy nhận được push thì không tự đặt, và bỏ lịch đã đặt trước đó', () async {
    await scheduler.sync([reminder('a', const Duration(hours: 1))]);
    enabled = false;
    await scheduler.sync([reminder('a', const Duration(hours: 1))]);
    expect(alarms.pending, isEmpty);
  });
}

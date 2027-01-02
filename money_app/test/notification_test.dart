import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_app/core/database/app_database.dart';
import 'package:money_app/core/di/injection.dart';
import 'package:money_app/core/sync/dao/sync_dao.dart';
import 'package:money_app/core/sync/record_cache.dart';
import 'package:money_app/features/notification/domain/entities/app_notification.dart';
import 'package:money_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:money_app/features/notification/presentation/cubit/notification_cubit.dart';
import 'package:money_app/features/notification/presentation/pages/notification_list_page.dart';
import 'package:money_app/l10n/app_localizations.dart';

AppNotification _item(String id, {bool isRead = false, int minute = 0}) => AppNotification(
      id: id,
      type: 'bill',
      relatedId: 'r',
      title: 'Hoá đơn $id',
      body: 'Đến hạn',
      createdAt: DateTime.utc(2027, 1, 2, 3, minute),
      isRead: isRead,
    );

class _Repository implements NotificationRepository {
  List<AppNotification> items;
  bool fails = false;
  final marked = <List<String>>[];

  _Repository(this.items);

  @override
  Future<List<AppNotification>?> getSavedNotifications() async => null;

  @override
  Future<List<AppNotification>> getNotifications() async => fails ? throw Exception('lỗi') : items;

  @override
  Future<void> markRead(List<AppNotification> shown) async {
    if (fails) throw Exception('lỗi');
    marked.add([for (final n in shown) n.id]);
    items = [for (final n in items) shown.contains(n) ? n.asRead() : n];
  }
}

void main() {
  test('đọc hết thì số về 0, tải hỏng thì giữ danh sách đang có', () async {
    final repository = _Repository([_item('b', minute: 1), _item('a', isRead: true)]);
    final cubit = NotificationCubit(repository);

    await cubit.load();
    expect(cubit.state.unreadCount, 1);

    await cubit.markAllRead();
    await cubit.markAllRead();
    expect(cubit.state.unreadCount, 0);
    expect(repository.marked, [['b', 'a']]);

    repository.fails = true;
    await cubit.load();
    expect(cubit.state.items, hasLength(2));

    cubit.clear();
    expect(cubit.state.items, isNull);
  });

  test('bản lưu trong máy đọc lại y nguyên', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final cache = RecordCache(database, SyncDao(database));

    await cache.replaceAll('notification', [_item('a').toJson()]);

    expect((await cache.readKnown('notification'))!.map(AppNotification.fromJson), [_item('a')]);
  });

  testWidgets('mở màn là đã đọc, nhưng cái mới vẫn được chỉ ra', (tester) async {
    final repository = _Repository([_item('b', minute: 1), _item('a', isRead: true)]);
    final cubit = NotificationCubit(repository);
    sl.registerSingleton<NotificationCubit>(cubit);
    addTearDown(sl.reset);
    await cubit.load();

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: NotificationListPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Hoá đơn b'), findsOneWidget);
    expect(find.text('Hoá đơn a'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Chưa đọc')), findsOneWidget);
    expect(cubit.state.unreadCount, 0);
    expect(repository.marked, hasLength(1));
  });
}

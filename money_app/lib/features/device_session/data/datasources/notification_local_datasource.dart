import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/notification.dart';

part 'notification_local_datasource.g.dart';

/// Local data source for notifications using Drift
@DriftAccessor(tables: [NotificationsTable])
class NotificationLocalDataSource extends DatabaseAccessor<AppDatabase>
    with _$NotificationLocalDataSourceMixin {
  NotificationLocalDataSource(super.db);

  /// Get all notifications for a user
  Future<List<AppNotification>> getNotifications(
    String userId, {
    int? limit,
    int? offset,
  }) async {
    final query = select(notificationsTable)
      ..where((tbl) => tbl.userId.equals(userId) & tbl.isDismissed.equals(false))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]);

    if (limit != null) {
      query.limit(limit, offset: offset ?? 0);
    }

    final results = await query.get();
    return results.map(_mapToEntity).toList();
  }

  /// Get unread notification count
  Future<int> getUnreadCount(String userId) async {
    final count = await (selectOnly(notificationsTable)
          ..addColumns([notificationsTable.id.count()])
          ..where(notificationsTable.userId.equals(userId) &
              notificationsTable.isRead.equals(false) &
              notificationsTable.isDismissed.equals(false)))
        .map((row) => row.read(notificationsTable.id.count()))
        .getSingle();
    return count ?? 0;
  }

  /// Get notification by ID
  Future<AppNotification?> getNotification(String id) async {
    final results = await (select(notificationsTable)
          ..where((tbl) => tbl.id.equals(id))
          ..limit(1))
        .get();
    return results.isNotEmpty ? _mapToEntity(results.first) : null;
  }

  /// Insert or update notification
  Future<void> upsertNotification(AppNotification notification) async {
    await into(notificationsTable).insertOnConflictUpdate(
      NotificationsTableCompanion.insert(
        id: notification.id,
        userId: notification.userId,
        type: notification.type.name,
        title: notification.title,
        body: notification.body,
        data: Value(notification.data != null ? JSON.encode(notification.data) : null),
        priority: notification.priority.name,
        isRead: Value(notification.isRead),
        isDismissed: Value(notification.isDismissed),
        createdAt: notification.createdAt,
        readAt: Value(notification.readAt),
        relatedDeviceId: Value(notification.relatedDeviceId),
        actionLink: Value(notification.actionLink),
      ),
    );
  }

  /// Mark notification as read
  Future<void> markAsRead(String id) async {
    await (update(notificationsTable)..where((tbl) => tbl.id.equals(id)))
        .write(NotificationsTableCompanion(
      isRead: const Value(true),
      readAt: Value(DateTime.now()),
    ));
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    await (update(notificationsTable)
          ..where((tbl) =>
              tbl.userId.equals(userId) &
              tbl.isRead.equals(false) &
              tbl.isDismissed.equals(false)))
        .write(const NotificationsTableCompanion(
      isRead: Value(true),
      readAt: const Value(null),
    ));
  }

  /// Dismiss notification
  Future<void> dismissNotification(String id) async {
    await (update(notificationsTable)..where((tbl) => tbl.id.equals(id)))
        .write(const NotificationsTableCompanion(
      isDismissed: Value(true),
    ));
  }

  /// Delete notification
  Future<void> deleteNotification(String id) async {
    await (delete(notificationsTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Clear all notifications for a user
  Future<void> clearAll(String userId) async {
    await (delete(notificationsTable)..where((tbl) => tbl.userId.equals(userId)))
        .go();
  }

  /// Watch notifications for a user (real-time updates)
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return (select(notificationsTable)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.isDismissed.equals(false))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
        .watch()
        .map((rows) => rows.map(_mapToEntity).toList());
  }

  /// Watch unread count
  Stream<int> watchUnreadCount(String userId) {
    return (selectOnly(notificationsTable)
          ..addColumns([notificationsTable.id.count()])
          ..where(notificationsTable.userId.equals(userId) &
              notificationsTable.isRead.equals(false) &
              notificationsTable.isDismissed.equals(false)))
        .watch()
        .map((row) => row.read(notificationsTable.id.count()) ?? 0);
  }

  AppNotification _mapToEntity(NotificationsTableData data) {
    return AppNotification(
      id: data.id,
      userId: data.userId,
      type: NotificationType.values.firstWhere(
        (e) => e.name == data.type,
        orElse: () => NotificationType.general,
      ),
      title: data.title,
      body: data.body,
      data: data.data != null ? JSON.decode(data.data!) as Map<String, dynamic> : null,
      priority: NotificationPriority.values.firstWhere(
        (e) => e.name == data.priority,
        orElse: () => NotificationPriority.normal,
      ),
      isRead: data.isRead,
      isDismissed: data.isDismissed,
      createdAt: data.createdAt,
      readAt: data.readAt,
      relatedDeviceId: data.relatedDeviceId,
      actionLink: data.actionLink,
    );
  }
}

/// JSON helper
class JSON {
  static String encode(dynamic object) {
    // Simple JSON encoder for drift
    return object.toString();
  }

  static dynamic decode(String source) {
    return source;
  }
}
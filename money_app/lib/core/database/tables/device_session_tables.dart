import 'package:drift/drift.dart';

part 'device_session_tables.g.dart';

/// Table for storing device sessions
class DeviceSessionsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text().unique()();
  TextColumn get deviceId => text()();
  TextColumn get userId => text()();
  TextColumn get deviceName => text()();
  TextColumn get platform => text()();
  TextColumn get appVersion => text().nullable()();
  TextColumn get pushToken => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get lastActiveAt => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get location => text().nullable()();
  TextColumn get ipAddress => text().nullable()();
}

/// Table for storing notifications
class NotificationsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get notificationId => text().unique()();
  TextColumn get userId => text()();
  TextColumn get type => text()(); // newLogin, sessionRevoked, etc.
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get data => text().nullable()(); // JSON encoded
  TextColumn get priority => text().withDefault(const Constant('normal'))();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  BoolColumn get isDismissed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get readAt => dateTime().nullable()();
  TextColumn get relatedDeviceId => text().nullable()();
  TextColumn get actionLink => text().nullable()();
}

/// Table for storing realtime events
class RealtimeEventsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get eventId => text().unique()();
  TextColumn get eventType => text()();
  TextColumn get payload => text()(); // JSON encoded
  BoolColumn get isProcessed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get processedAt => dateTime().nullable()();
}